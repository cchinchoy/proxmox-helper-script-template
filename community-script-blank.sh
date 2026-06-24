#!/usr/bin/env bash
source <(curl -fsSL https://raw.githubusercontent.com/community-scripts/ProxmoxVE/main/misc/build.func)
# Copyright (c) 2026
# Author: Your Name
# License: MIT
# Source: TODO: project website
# Github: TODO: project repository

# Blank Community-Scripts style LXC launcher.
# Copy this file and replace the TODO values for a specific app.

APP="TODO App Name"
var_tags="${var_tags:-TODO_TAG}"
var_cpu="${var_cpu:-2}"
var_ram="${var_ram:-2048}"
var_disk="${var_disk:-8}"
var_os="${var_os:-debian}"
var_version="${var_version:-13}"
var_arm64="${var_arm64:-yes}"
var_unprivileged="${var_unprivileged:-1}"

header_info "$APP"
variables
color
catch_errors

function update_script() {
  header_info
  check_container_storage
  check_container_resources

  # TODO: Change this to the app install directory.
  if [[ ! -d /opt/TODO_APP_SLUG/ ]]; then
    msg_error "No ${APP} Installation Found!"
    exit
  fi

  # TODO: Replace this section with the app update steps.
  # Examples:
  # - git pull in /opt/TODO_APP_SLUG
  # - npm install --omit=dev
  # - fetch_and_deploy_gh_release ...
  # - systemctl restart TODO_SERVICE

  msg_info "Stopping service"
  systemctl stop TODO_SERVICE
  msg_ok "Service stopped"

  msg_info "Updating ${APP}"
  # TODO: Add update commands here.
  msg_ok "${APP} updated"

  msg_info "Starting service"
  systemctl start TODO_SERVICE
  msg_ok "Service started"

  msg_ok "Updated successfully!"
  exit
}

start
build_container
description

msg_ok "Completed successfully!\n"
echo -e "${CREATING}${GN}${APP} setup has been successfully initialized!${CL}"
echo -e "${INFO}${YW}Access it using the following URL:${CL}"
echo -e "${GATEWAY}${BGN}http://${IP}:TODO_PORT${CL}"
