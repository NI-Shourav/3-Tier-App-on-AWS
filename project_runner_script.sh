#!/bin/bash

echo "########## Updating system packages... Starting ##########"
sudo apt update && sudo apt install -y libatomic1 nginx
echo "########## System packages installed and updated... Successful ##########"


echo "########## Setup env and install nvm, node ... Starting ##########"
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.4/install.sh | bash
\. "$HOME/.nvm/nvm.sh"
nvm install 25
node -v
npm -v
echo "########## Setup env and install nvm, node ... Successful ##########"


echo "########## Cloning repo & setup mongo db ... Starting ##########"
git clone https://github.com/NI-Shourav/3-Tier-App-on-AWS.git
cd 3-Tier-App-on-AWS
mv db-setup.sh ..
cd ..
sudo chmod 700 db-setup.sh
sudo ./db-setup.sh
echo "########## Cloning repo & setup mongo db ... Successful ##########"


echo "########## Backend Setup ... Starting ##########"
cd 3-Tier-App-on-AWS/backend/
npm ci
nohup node server.js &
echo "########## Backend started in the background... Successful ##########"

echo "########## Frontend Setup ... Starting ##########"
cd ../frontend/
npm ci
PUBLIC_IP=$(curl -s ifconfig.me)
echo "VITE_BASE_URL=http://$PUBLIC_IP:5000/api/" > .env
npm run build
sudo cp -r dist/* /var/www/html/
cd ../..
echo "########## Nginx running ... Successful ##########"
sudo systemctl restart nginx