# How to Run the Application Locally (Using Docker)

First things first you need to have Docker installed on your mchine. If youre on Windows or Mac, install Docker Desktop. If youre on Linux, install Docker Engine directly via your distros package manager.
Once Docker is set up, the next step is creating your Dockerfile or docker-compose.yml, depending on your use case. If youre working with a single service, a Dockerfile is enough. If youre running multiple services together (which is the case here we have the frontend and backend).

The basic Docker workflow looks like this:


Build the image from your Dockerfile
docker build -t <image_name> .

Run a container from that image

docker run --name <container_name> <image_name>

But in a real project workflow, especially when you need to store your images in a registry, the process goes:

Login to your container registry — whether thats Docker Hub, Azure Container Registry (ACR), or any other artifactory like JFROG:

docker login <registry_url>
or for ACR specifically: az acr login --name <acr_name>

Build the image using the Dockerfile, tagging it with your registry path:

docker build -t <registry_url>/<image_name>:<tag> .

Push the image to your registry/artifactory so it's stored and accessible for deployments:

docker push <registry_url>/<image_name>:<tag>

Run the image — either locally for testing or on your target environment, pulling from the registry:

docker run --name <container_name> <registry_url>/<image_name>:<tag>

For local development with all services running together, just use Docker Compose:

docker compose up --build

# How to Run the Application Locally (Using Kubernetes)
Before anything else, you need to have Minikube installed on your machine. 
Minikube basically gives you a local single-node Kubernetes cluster, its perfect for testing and development without needing to spin up an actual cloud cluster. 
Youll also need kubectl installed since that's how you interact with the cluster

To get started, spin up your Minikube cluster using command "minikube start"

This creates a local Kubernetes cluster on your machine. You can verify its running with:

"kubectl cluster-info or kubectl get nodes"

Now to deploy your application locally, you must have your manifest file (yaml) to be created then run the command 

"kubectl apply -f <file_name>" (e.g Deployment yaml, Service yaml, Ingress yaml, or the manfiest file itself)

Take note: on the deployment yaml you must specify the image that youve created on the upper part (docker build) 


# How to configure and run the CI/CD pipeline

On this pipeline structure

Since we're talking about azure devops pipeline, i align all of the yml files into the standard code for azdo (just a segway my forte is github action), anyways, the file structure has a reusable template (best practice) which is located to .pipelines/reusable. Each application (frontend, backend) has its own cicd.yml that references these shared templates.


This is how i configure and run this CICD

The pipeline stages has 4 capabilities and it is tight up with GitOps (somehow) for the gitflow. but since it was mock up, the folder is all in one but the real best practices is 1 repo = 1 microservices.

the CI part are

1. test -> it will just install node.js and run npm ci and npm test (this is just an example if the application runs with npm otherwise the best practice is to have test.sh or shell file to run their test scripts)
2. Scan -> here, what ive done was to get the build number and just a placeholder for security scanning but i have an example for trivy.
3. build and push -> Builds the Docker image and pushes it to Artifactory via JFrog CLI. That's what I'm comfortable using since I havent tried ACR yet.


CD stage:

  4. Deploy -> Fetches a namespace-scoped kubeconfig from Azure Key Vault, then runs kubectl set image to update the deployment with the new image tag and waits for rollout to complete.

  Branch -> Environment Mapping

  The CD stage uses compile-time expressions (${{ if }}) to determine the target environment based on the source branch. Only the matching    
  deploy stage appears in the pipeline run.


since we have branching strategy (git flow), heres the high level structure of the pipeline 


feature/* -> Test + Scan

develop -> Test + Scan + Build - Deploy to DEV dev-ns kubeconfig-dev-ns

bugfix/* ->  Test + Scan + Build - Deploy to UAT - uat-ns - kubeconfig-uat-ns

release/* - Test + Scan + Build - Deploy to UAT - uat-ns - kubeconfig-uat-ns

main - Test + Scan + Build - Deploy to PROD - prod-ns - kubeconfig-prod-ns



## Pipeline requirements


ARTIFACTORY_URL

ARTIFACTORY_USER

ARTIFACTORY_PASSWORD

REGISTRY_URL

AZURE_SERVICE_CONNECTION

KEYVAULT_NAME

# How to deploy the application to Kubernetes

In kubernetes there are several ways to deploy.

So in traditional way (kubectl apply)

we just use this command and have the manifest file included as flag of it 

for example just go to the manifest-traiditonal-way folder and run

kubectl apply -f <file_name> -n <namespace>

 this is the raw way, you update the image tag manually on the deployment yaml then apply it. works but not ideal for real projects since you have to touch the yaml everytime theres a new image tag.

next, the Helm way. 

this is the one I use on the pipeline (partially but i havent finish it because its already late night and I don't have many time to do this lol time check 4:16AM, i started 9PM April 16). since we already have helm-charts/frontend-app and helm-charts/backend-app scafolded, just run: 

helm upgrade --install backend-app helm-charts/backend-app --namespace dev-ns --kubeconfig=/path/to/kubeconfig --atomic --set image.repository=<registry_url>/docker-local/backend-app --set image.tag=<build_number> 

same thing for frontend-app. 

the --atomic flag is important because if the deployment fails mid-way it will rollback automatically, no half-broken state. 

the --kubeconfig flag points to the namespace-scoped kubeconfig that we pull from Azure Key Vault on the pipeline (thats why we have kubeconfig-dev-ns, kubeconfig-uat-ns, kubeconfig-prod-ns as secrets).


Take note: the namespace must already exist on the cluster before you run the helm command, otherwise it will fail. You can create it via:  

  kubectl create namespace <namespace_sample>


Automated way (via Azure DevOps pipeline)

this is the ideal way in a real project. you just push code to the branch and the pipeline handles everything — test, scan, build, push the image to artifactory, then deploy via helm to the matching environment based on the branch (develop -> dev-ns, release/bugfix -> uat-ns, main -> prod-ns). no manual kubectl or helm commands, just git push and let the pipeline do the work.


---
# File structure on how my code works

So technically, I didnt follow whats the azure-demo due to when im trying to open it i get 404 error for some reason. See on the @error.png file. 

But what Ive done was I created my own frontend-app and backend-app just to simulate this locally and thru remote (Azure).

## My pre-requisite are

minikube 
docker (optional because minikube has a built-in feature) \
minikube addons enable ingress (to test the host url on the manifest file locally) \
kubectl \
azure cli \
terraform cli \
helm cli

On the tech stacks frontend - react, backend - nodejs. Just a simple scafolding same thing with the helm.

## To run the 2 applications using minikube 

all you need is nodejs, docker and minikube. 

first step to build the image 

go to the repostirory of frotnend-app and run docker build -t frontend-app:v3 .

same thing with bakcned-app and run  docker build -t backend-app:v1 .

to align all the image set on the values.yaml on the helm-charts manifest file

run minikube start to create a cluster locally
run minikube addons enable ingress as well

then just run helm install front-end . (if you are on the directory of the frontend-app) and same as well on the backend,

Take Note: it will just deploy to the default namespace

to try the ingress just use this url that ive set on the ingress manifest file "http://frontend-test-app-ralph.com/"

same as well on the traditional way the manifest-traditional-way

just use kubectl -f apply on the manifest file then voila.

---
# Terraform

On the terraform I just created a working private AKS cluster and it works perfectly based on my experience, 

So what Ive done here was to create resource-group, networks (virtual network, subnet, NSG, firewall), and the AKS. 

just log in your azure account using az cli, then use the command terraform init, terrafor plan and apply.

some of the names are hardcoded I didnt put to the variables.tf due to lacking of time but since this is rush and I only take around 8 hours for all and all, this is better if i use terraform modules in the registry, much cleaner.

for the firewall that I put, that was the pre-requisite or required fqdn outbound of the AKS if the cluster is private. For your reference just go to @AKS.png


# CICD



# Helm charts

For a quick provision, I just use the scafolding helm create command on each microservices (simulation repostiory) on this, I havent use the network policies for the reason that based on my experience since the i am cloudops/devsecops and our security team only have a visibility on the NSG rules (infra level) that was our the "network policies" practices. But im not limited on that specially this year i am planning to achieve to become 6th member of kubestronaut here in the philippines.

