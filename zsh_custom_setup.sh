#!/bin/bash

# zsh 個人化設定安裝腳本（進階版）
# 包含 SSH config、sshpass、brew 套件管理
# 使用方式: bash install_custom_zsh.sh

set -e

echo "================================================"
echo "  ZSH 個人化設定安裝程式 (進階版)"
echo "  Custom User Profile Installer"
echo "================================================"
echo ""

# 顏色定義
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# 設定路徑
ZSH_PROFILES_DIR="$HOME/.zsh_profiles"
BACKUP_DIR="$HOME/.zsh_backup_$(date +%Y%m%d_%H%M%S)"
BREW_PACKAGES_FILE="$HOME/.zsh_brew_packages.txt"

# 檢查是否安裝 Homebrew
check_homebrew() {
    if ! command -v brew &> /dev/null; then
        echo -e "${YELLOW}未檢測到 Homebrew，是否要安裝？ (y/n)${NC}"
        read -r response
        if [[ "$response" =~ ^[Yy]$ ]]; then
            echo -e "${BLUE}安裝 Homebrew...${NC}"
            /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        else
            echo -e "${YELLOW}⚠ 跳過 Homebrew 相關功能${NC}"
        fi
    fi
}

# 備份現有設定
backup_config() {
    if [ -f "$HOME/.zshrc" ]; then
        echo -e "${YELLOW}發現現有 .zshrc，進行備份...${NC}"
        mkdir -p "$BACKUP_DIR"
        cp "$HOME/.zshrc" "$BACKUP_DIR/.zshrc"
        echo -e "${GREEN}✓ 已備份至: $BACKUP_DIR${NC}"
    fi
    
    if [ -f "$HOME/.ssh/config" ]; then
        echo -e "${YELLOW}備份 SSH config...${NC}"
        mkdir -p "$BACKUP_DIR"
        cp "$HOME/.ssh/config" "$BACKUP_DIR/ssh_config"
        echo -e "${GREEN}✓ SSH config 已備份${NC}"
    fi
}

# 建立設定檔目錄
create_directories() {
    echo -e "${BLUE}建立設定檔目錄...${NC}"
    mkdir -p "$ZSH_PROFILES_DIR"
    mkdir -p "$HOME/.ssh"
    echo -e "${GREEN}✓ 目錄已建立${NC}"
}

# 建立預設 brew 套件清單
create_brew_packages_list() {
    echo -e "${BLUE}建立預設 brew 套件清單...${NC}"
    
    cat > "$BREW_PACKAGES_FILE" << 'EOF'
# Brew 必裝套件清單
# 每行一個套件名稱，# 開頭為註解

# 基本工具
git
wget
curl
tree

# 開發工具
jq
htop
tmux
vim

# SSH 相關
sshpass

# 其他實用工具
fzf
ripgrep
bat
exa

# 可選工具（取消註解以啟用）
# docker
# docker-compose
# node
# python3
# go
EOF

    echo -e "${GREEN}✓ 套件清單已建立: $BREW_PACKAGES_FILE${NC}"
}

# 建立主要 .zshrc 檔案
create_main_zshrc() {
    echo -e "${BLUE}建立主要 .zshrc 設定檔...${NC}"
    
    cat > "$HOME/.zshrc" << 'ZSHRC_EOF'
# ================================================
# ZSH 個人化設定（進階版）
# Custom User Profile Configuration
# 包含 SSH、sshpass、brew 套件管理
# ================================================

# 開啟時顯示歡迎畫面
show_welcome() {
    cat << "EOF"
╔═══════════════════════════════════════════════════╗
║                                                   ║
║     ██╗    ██╗███████╗██╗      ██████╗ ██████╗   ║
║     ██║    ██║██╔════╝██║     ██╔════╝██╔═══██╗  ║
║     ██║ █╗ ██║█████╗  ██║     ██║     ██║   ██║  ║
║     ██║███╗██║██╔══╝  ██║     ██║     ██║   ██║  ║
║     ╚███╔███╔╝███████╗███████╗╚██████╗╚██████╔╝  ║
║      ╚══╝╚══╝ ╚══════╝╚══════╝ ╚═════╝ ╚═════╝   ║
║                                                   ║
║            歡迎回來，Custom User！               ║
║                 今天也要加油喔 💪                 ║
║                                                   ║
╚═══════════════════════════════════════════════════╝
EOF
    echo ""
    echo "📅 $(date '+%Y年%m月%d日 %A %H:%M:%S')"
    echo "💻 主機: $(hostname)"
    echo "📂 當前目錄: $(pwd)"
    echo ""
}

# 顯示歡迎畫面
show_welcome

# ================================================
# Homebrew 套件管理
# ================================================

export BREW_PACKAGES_FILE="$HOME/.zsh_brew_packages.txt"

# 安裝套件清單中的所有套件
brew_install_all() {
    if ! command -v brew &> /dev/null; then
        echo "❌ Homebrew 未安裝"
        return 1
    fi
    
    if [[ ! -f "$BREW_PACKAGES_FILE" ]]; then
        echo "❌ 找不到套件清單檔案: $BREW_PACKAGES_FILE"
        return 1
    fi
    
    echo "開始安裝套件..."
    while IFS= read -r package; do
        # 跳過空行和註解
        [[ -z "$package" || "$package" =~ ^[[:space:]]*# ]] && continue
        
        # 移除前後空白
        package=$(echo "$package" | xargs)
        
        if brew list "$package" &>/dev/null; then
            echo "✓ $package 已安裝"
        else
            echo "📦 安裝 $package..."
            brew install "$package"
        fi
    done < "$BREW_PACKAGES_FILE"
    
    echo "✅ 套件安裝完成"
}

# 更新所有已安裝的套件
brew_update_all() {
    if ! command -v brew &> /dev/null; then
        echo "❌ Homebrew 未安裝"
        return 1
    fi
    
    echo "🔄 更新 Homebrew..."
    brew update
    
    echo "🔄 升級所有套件..."
    brew upgrade
    
    echo "🧹 清理舊版本..."
    brew cleanup
    
    echo "✅ 更新完成"
}

# 檢查套件清單
brew_check_list() {
    if [[ ! -f "$BREW_PACKAGES_FILE" ]]; then
        echo "❌ 找不到套件清單檔案"
        return 1
    fi
    
    echo "📋 套件清單:"
    echo "檔案位置: $BREW_PACKAGES_FILE"
    echo ""
    
    local installed=0
    local not_installed=0
    
    while IFS= read -r package; do
        [[ -z "$package" || "$package" =~ ^[[:space:]]*# ]] && continue
        package=$(echo "$package" | xargs)
        
        if brew list "$package" &>/dev/null; then
            echo "  ✓ $package (已安裝)"
            ((installed++))
        else
            echo "  ✗ $package (未安裝)"
            ((not_installed++))
        fi
    done < "$BREW_PACKAGES_FILE"
    
    echo ""
    echo "統計: 已安裝 $installed 個，未安裝 $not_installed 個"
}

# 編輯套件清單
brew_edit_list() {
    if [[ ! -f "$BREW_PACKAGES_FILE" ]]; then
        echo "❌ 找不到套件清單檔案"
        return 1
    fi
    
    ${EDITOR:-vim} "$BREW_PACKAGES_FILE"
}

# ================================================
# SSH 與 sshpass 整合
# ================================================

# SSH 設定檔路徑
export SSH_CONFIG="$HOME/.ssh/config"

# 快速 SSH 連線（支援 sshpass）
sshl() {
    local host=$1
    
    if [[ -z "$host" ]]; then
        echo "使用方式: sshl <主機名稱或別名>"
        echo ""
        list_ssh_hosts
        return 1
    fi
    
    # 檢查是否在 SSH config 中
    if grep -q "^Host $host$" "$SSH_CONFIG" 2>/dev/null; then
        echo "🔗 連接到 $host..."
        ssh "$host"
    else
        echo "❌ 找不到主機: $host"
        echo "可用的主機:"
        list_ssh_hosts
        return 1
    fi
}

# 使用 sshpass 連線
sshp() {
    local host=$1
    local password=$2
    
    if [[ -z "$host" ]]; then
        echo "使用方式: sshp <主機> [密碼]"
        echo "如果不提供密碼，將會提示輸入"
        return 1
    fi
    
    if ! command -v sshpass &> /dev/null; then
        echo "❌ sshpass 未安裝"
        echo "請執行: brew install sshpass"
        return 1
    fi
    
    if [[ -z "$password" ]]; then
        echo "請輸入密碼:"
        read -s password
        echo ""
    fi
    
    echo "🔗 使用密碼連接到 $host..."
    sshpass -p "$password" ssh -o StrictHostKeyChecking=no "$host"
}

# 列出所有 SSH 主機
list_ssh_hosts() {
    if [[ ! -f "$SSH_CONFIG" ]]; then
        echo "SSH config 檔案不存在"
        return 1
    fi
    
    echo "📋 可用的 SSH 主機:"
    grep "^Host " "$SSH_CONFIG" | grep -v "\*" | awk '{print "  - " $2}'
}

# 新增 SSH 主機設定
add_ssh_host() {
    local name=$1
    local hostname=$2
    local user=$3
    local port=${4:-22}
    local key=${5:-}
    
    if [[ -z "$name" || -z "$hostname" || -z "$user" ]]; then
        echo "使用方式: add_ssh_host <別名> <主機> <使用者> [埠口] [金鑰檔案]"
        echo "範例: add_ssh_host myserver 192.168.1.100 ubuntu 22 ~/.ssh/id_rsa"
        return 1
    fi
    
    # 建立 SSH config 如果不存在
    touch "$SSH_CONFIG"
    chmod 600 "$SSH_CONFIG"
    
    # 檢查是否已存在
    if grep -q "^Host $name$" "$SSH_CONFIG" 2>/dev/null; then
        echo "❌ 主機別名已存在: $name"
        return 1
    fi
    
    # 新增設定
    cat >> "$SSH_CONFIG" << EOF

Host $name
    HostName $hostname
    User $user
    Port $port
EOF

    if [[ -n "$key" ]]; then
        echo "    IdentityFile $key" >> "$SSH_CONFIG"
    fi
    
    echo "✅ 已新增 SSH 主機: $name"
    echo "   主機: $hostname"
    echo "   使用者: $user"
    echo "   埠口: $port"
    [[ -n "$key" ]] && echo "   金鑰: $key"
    echo ""
    echo "使用 'sshl $name' 連線"
}

# 編輯 SSH config
edit_ssh_config() {
    if [[ ! -f "$SSH_CONFIG" ]]; then
        touch "$SSH_CONFIG"
        chmod 600 "$SSH_CONFIG"
    fi
    
    ${EDITOR:-vim} "$SSH_CONFIG"
}

# ================================================
# 多身份設定檔系統
# ================================================

export ZSH_PROFILES_DIR="$HOME/.zsh_profiles"

# 切換身份的函數
switch_profile() {
    local profile=$1
    local profile_file="$ZSH_PROFILES_DIR/$profile.zsh"
    
    if [[ -z "$profile" ]]; then
        echo "❌ 請指定身份名稱"
        echo "使用方式: switch_profile <身份名稱>"
        echo ""
        list_profiles
        return 1
    fi
    
    if [[ -f "$profile_file" ]]; then
        source "$profile_file"
        export CURRENT_PROFILE="$profile"
        echo "✅ 已切換至 [$profile] 身份"
        
        # 顯示當前設定
        if [[ -n "$GIT_AUTHOR_NAME" ]]; then
            echo "   Git: $GIT_AUTHOR_NAME <$GIT_AUTHOR_EMAIL>"
        fi
        if [[ -n "$PROFILE_SSH_HOSTS" ]]; then
            echo "   SSH 主機: $PROFILE_SSH_HOSTS"
        fi
    else
        echo "❌ 找不到設定檔: $profile"
        echo ""
        list_profiles
        return 1
    fi
}

# 顯示當前身份
show_profile() {
    if [[ -n "$CURRENT_PROFILE" ]]; then
        echo "當前身份: $CURRENT_PROFILE"
        if [[ -n "$GIT_AUTHOR_NAME" ]]; then
            echo "Git: $GIT_AUTHOR_NAME <$GIT_AUTHOR_EMAIL>"
        fi
        if [[ -n "$PROFILE_SSH_HOSTS" ]]; then
            echo "SSH 主機: $PROFILE_SSH_HOSTS"
        fi
    else
        echo "尚未設定身份"
    fi
}

# 列出所有可用身份
list_profiles() {
    echo "可用的身份設定檔:"
    if [[ -d "$ZSH_PROFILES_DIR" ]]; then
        local profiles=($(ls "$ZSH_PROFILES_DIR" 2>/dev/null | sed 's/\.zsh$//'))
        if [[ ${#profiles[@]} -eq 0 ]]; then
            echo "  (尚無設定檔)"
        else
            for profile in "${profiles[@]}"; do
                if [[ "$profile" == "$CURRENT_PROFILE" ]]; then
                    echo "  ✓ $profile (當前)"
                else
                    echo "  - $profile"
                fi
            done
        fi
    else
        echo "  (設定檔目錄不存在)"
    fi
}

# 建立新的身份設定檔
create_profile() {
    local profile=$1
    if [[ -z "$profile" ]]; then
        echo "❌ 請指定身份名稱"
        echo "使用方式: create_profile <身份名稱>"
        return 1
    fi
    
    local profile_file="$ZSH_PROFILES_DIR/$profile.zsh"
    
    if [[ -f "$profile_file" ]]; then
        echo "❌ 設定檔已存在: $profile"
        return 1
    fi
    
    cat > "$profile_file" << EOF
# $profile 身份設定檔

# Git 設定
export GIT_AUTHOR_NAME="Custom User"
export GIT_AUTHOR_EMAIL="$profile@example.com"
export GIT_COMMITTER_NAME="Custom User"
export GIT_COMMITTER_EMAIL="$profile@example.com"

# SSH 主機（逗號分隔）
export PROFILE_SSH_HOSTS="server1,server2"

# 自訂別名
alias gc='git commit'
alias gp='git push'
alias gl='git log --oneline --graph'
alias gs='git status'

# SSH 快速連線別名
# alias srv1='sshl server1'
# alias srv2='sshl server2'

# 自訂提示符
PS1='%F{cyan}[$profile]%f %F{yellow}%~%f $ '

echo "[$profile] 設定已載入"
EOF
    
    echo "✅ 已建立新的身份設定檔: $profile"
    echo "   檔案位置: $profile_file"
    echo "   使用 'sp $profile' 切換到此身份"
    echo "   使用 'vim $profile_file' 編輯設定"
}

# ================================================
# 別名設定
# ================================================

# 身份切換相關
alias sp='switch_profile'
alias profile='show_profile'
alias lsp='list_profiles'
alias mkprofile='create_profile'

# Brew 套件管理
alias brewi='brew_install_all'
alias brewu='brew_update_all'
alias brewl='brew_check_list'
alias brewe='brew_edit_list'

# SSH 相關
alias sshl='sshl'
alias sshp='sshp'
alias lssh='list_ssh_hosts'
alias addssh='add_ssh_host'
alias editssh='edit_ssh_config'

# 常用指令
alias ll='ls -lah'
alias la='ls -A'
alias l='ls -CF'
alias ..='cd ..'
alias ...='cd ../..'
alias ~='cd ~'

# Git 相關
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git log --oneline --graph --all'
alias gd='git diff'

# ================================================
# 自動切換身份（根據目錄）
# ================================================

auto_switch_profile() {
    case "$PWD" in
        "$HOME/work"*)
            if [[ "$CURRENT_PROFILE" != "work" ]] && [[ -f "$ZSH_PROFILES_DIR/work.zsh" ]]; then
                switch_profile work
            fi
            ;;
        "$HOME/personal"*)
            if [[ "$CURRENT_PROFILE" != "personal" ]] && [[ -f "$ZSH_PROFILES_DIR/personal.zsh" ]]; then
                switch_profile personal
            fi
            ;;
        "$HOME/opensource"*)
            if [[ "$CURRENT_PROFILE" != "opensource" ]] && [[ -f "$ZSH_PROFILES_DIR/opensource.zsh" ]]; then
                switch_profile opensource
            fi
            ;;
    esac
}

# 目錄變更時自動切換
chpwd() {
    auto_switch_profile
}

# ================================================
# 初始化
# ================================================

# 如果有 custom_user 身份，預設載入
if [[ -f "$ZSH_PROFILES_DIR/custom_user.zsh" ]]; then
    switch_profile custom_user
fi

# 顯示提示
if [[ -z "$CURRENT_PROFILE" ]]; then
    echo "💡 提示: 使用 'mkprofile <名稱>' 建立新的身份設定檔"
    echo "💡 提示: 使用 'lsp' 查看所有可用身份"
    echo "💡 提示: 使用 'brewl' 檢查 brew 套件狀態"
    echo "💡 提示: 使用 'lssh' 查看所有 SSH 主機"
fi

ZSHRC_EOF

    echo -e "${GREEN}✓ 主要設定檔已建立${NC}"
}

# 建立預設的身份設定檔
create_default_profiles() {
    echo -e "${BLUE}建立預設身份設定檔...${NC}"
    
    # custom_user 身份
    cat > "$ZSH_PROFILES_DIR/custom_user.zsh" << 'EOF'
# Custom User 預設身份

# Git 設定
export GIT_AUTHOR_NAME="Custom User"
export GIT_AUTHOR_EMAIL="custom_user@example.com"
export GIT_COMMITTER_NAME="Custom User"
export GIT_COMMITTER_EMAIL="custom_user@example.com"

# SSH 主機
export PROFILE_SSH_HOSTS=""

# 自訂別名
alias gc='git commit'
alias gp='git push'
alias gl='git log --oneline --graph'
alias proj='cd ~/projects'

# 提示符（綠色）
PS1='%F{green}[custom_user]%f %F{cyan}%~%f %F{yellow}➜%f  '

echo "✅ Custom User 身份已載入"
EOF
    echo -e "${GREEN}✓ custom_user 身份已建立${NC}"
    
    # personal 身份
    cat > "$ZSH_PROFILES_DIR/personal.zsh" << 'EOF'
# 個人專案身份

# Git 設定
export GIT_AUTHOR_NAME="Custom User"
export GIT_AUTHOR_EMAIL="personal@example.com"
export GIT_COMMITTER_NAME="Custom User"
export GIT_COMMITTER_EMAIL="personal@example.com"

# SSH 主機
export PROFILE_SSH_HOSTS="personal-server"

# 自訂別名
alias gc='git commit'
alias gp='git push'
alias proj='cd ~/personal/projects'

# 提示符（藍色）
PS1='%F{blue}[個人]%f %F{cyan}%~%f %F{yellow}➜%f  '

echo "✅ 個人身份已載入"
EOF
    echo -e "${GREEN}✓ personal 身份已建立${NC}"
    
    # work 身份（含 SSH 範例）
    cat > "$ZSH_PROFILES_DIR/work.zsh" << 'EOF'
# 工作專案身份

# Git 設定
export GIT_AUTHOR_NAME="Custom User"
export GIT_AUTHOR_EMAIL="work@company.com"
export GIT_COMMITTER_NAME="Custom User"
export GIT_COMMITTER_EMAIL="work@company.com"

# SSH 主機（多個用逗號分隔）
export PROFILE_SSH_HOSTS="work-dev,work-prod,work-staging"

# SSH 快速連線別名
alias dev='sshl work-dev'
alias prod='sshl work-prod'
alias staging='sshl work-staging'

# 工作相關別名
alias gc='git commit -s'
alias gp='git push'
alias proj='cd ~/work/projects'

# 提示符（紅色）
PS1='%F{red}[工作]%f %F{cyan}%~%f %F{yellow}➜%f  '

echo "✅ 工作身份已載入"
EOF
    echo -e "${GREEN}✓ work 身份已建立${NC}"
    
    # opensource 身份
    cat > "$ZSH_PROFILES_DIR/opensource.zsh" << 'EOF'
# 開源專案身份

# Git 設定
export GIT_AUTHOR_NAME="Custom User"
export GIT_AUTHOR_EMAIL="opensource@example.com"
export GIT_COMMITTER_NAME="Custom User"
export GIT_COMMITTER_EMAIL="opensource@example.com"

# SSH 主機
export PROFILE_SSH_HOSTS="github,gitlab"

# 自訂別名
alias gc='git commit'
alias gp='git push'
alias contrib='cd ~/opensource'

# 提示符（黃色）
PS1='%F{yellow}[開源]%f %F{cyan}%~%f %F{yellow}➜%f  '

echo "✅ 開源專案身份已載入"
EOF
    echo -e "${GREEN}✓ opensource 身份已建立${NC}"
}

# 建立 SSH config 範例
create_ssh_config_example() {
    echo -e "${BLUE}建立 SSH config 範例...${NC}"
    
    if [[ ! -f "$HOME/.ssh/config" ]]; then
        cat > "$HOME/.ssh/config" << 'EOF'
# SSH Config 範例
# 使用 'addssh' 指令新增主機
# 使用 'editssh' 編輯此檔案
# 使用 'lssh' 列出所有主機

# 全域設定
Host *
    ServerAliveInterval 60
    ServerAliveCountMax 3
    TCPKeepAlive yes
    
# 範例：工作伺服器
# Host work-dev
#     HostName dev.company.com
#     User your-username
#     Port 22
#     IdentityFile ~/.ssh/id_rsa_work

# 範例：個人伺服器
# Host personal-server
#     HostName 192.168.1.100
#     User ubuntu
#     Port 22
#     IdentityFile ~/.ssh/id_rsa

EOF
        chmod 600 "$HOME/.ssh/config"
        echo -e "${GREEN}✓ SSH config 範例已建立${NC}"
    else
        echo -e "${YELLOW}SSH config 已存在，跳過建立${NC}"
    fi
}

# 顯示完成訊息
show_completion() {
    echo ""
    echo "================================================"
    echo -e "${GREEN}✓ 安裝完成！${NC}"
    echo "================================================"
    echo ""
    echo "請執行以下指令以啟用新設定:"
    echo -e "${YELLOW}  source ~/.zshrc${NC}"
    echo ""
    echo "或者重新開啟終端機"
    echo ""
    echo -e "${BLUE}【身份管理】${NC}"
    echo "  sp <身份名稱>    - 切換身份"
    echo "  profile          - 顯示當前身份"
    echo "  lsp              - 列出所有身份"
    echo "  mkprofile <名稱> - 建立新身份"
    echo ""
    echo -e "${BLUE}【Brew 套件管理】${NC}"
    echo "  brewi            - 安裝套件清單中的所有套件"
    echo "  brewu            - 更新所有已安裝套件"
    echo "  brewl            - 檢查套件清單狀態"
    echo "  brewe            - 編輯套件清單"
    echo ""
    echo -e "${BLUE}【SSH 管理】${NC}"
    echo "  sshl <主機>      - SSH 連線（使用 config）"
    echo "  sshp <主機>      - SSH 連線（使用密碼/sshpass）"
    echo "  lssh             - 列出所有 SSH 主機"
    echo "  addssh           - 新增 SSH 主機"
    echo "  editssh          - 編輯 SSH config"
    echo ""
    echo -e "${BLUE}【預設身份】${NC}"
    echo "  - custom_user (預設)"
    echo "  - personal"
    echo "  - work (含 SSH 範例)"
    echo "  - opensource"
    echo ""
    echo -e "${BLUE}【重要檔案】${NC}"
    echo "  設定檔: ~/.zshrc"
    echo "  身份檔: ~/.zsh_profiles/"
    echo "  套件清單: ~/.zsh_brew_packages.txt"
    echo "  SSH Config: ~/.ssh/config"
    echo ""
    if [[ -d "$BACKUP_DIR" ]]; then
        echo "原始設定已備份至:"
        echo "  $BACKUP_DIR"
        echo ""
    fi
    
    echo -e "${YELLOW}下一步建議：${NC}"
    echo "1. 執行 'brewi' 安裝必要套件"
    echo "2. 執行 'editssh' 設定你的 SSH 主機"
    echo "3. 執行 'brewe' 自訂你的套件清單"
    echo "4. 編輯各個身份設定檔以符合你的需求"
}

# 主程式
main() {
    check_homebrew
    backup_config
    create_directories
    create_brew_packages_list
    create_main_zshrc
    create_default_profiles
    create_ssh_config_example
    show_completion
}

# 執行安裝
main