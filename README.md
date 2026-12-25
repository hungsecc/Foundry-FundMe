# Foundry FundMe

Hợp đồng gọi vốn viết bằng Solidity + Foundry. Ai cũng nạp ETH được (tối thiểu tương đương **$1**, quy đổi qua Chainlink ETH/USD), chỉ chủ hợp đồng rút được toàn bộ.

- Giá ETH/USD lấy từ Chainlink Price Feed, có kiểm tra giá hợp lệ, round hoàn tất và **chống giá cũ** (quá 3 giờ thì từ chối).
- Chạy local thì dùng price feed giả (`MockV3Aggregator`), không cần mạng thật.

## Cấu trúc

| Thư mục / file | Nội dung |
|---|---|
| `src/FundMe.sol` | Hợp đồng chính: `fund()`, `withdraw()` |
| `src/PriceConverter.sol` | Quy đổi ETH sang USD qua Chainlink |
| `script/DeployFundMe.s.sol` | Script deploy |
| `script/HelperConfig.s.sol` | Chọn price feed theo mạng (Sepolia thật / local giả) |
| `script/Interactions.s.sol` | Script nạp (`FundFundMe`) và rút (`WithdrawFundMe`) |
| `test/unit`, `test/integration` | Test đơn vị và test tích hợp |

## 1. Cài công cụ (một lần cho mỗi máy)

Windows dùng **WSL (Ubuntu)**; macOS/Linux dùng terminal bình thường.

```bash
sudo apt install git make        # macOS bỏ qua dòng này
curl -L https://foundry.paradigm.xyz | bash
# mở terminal mới rồi chạy:
foundryup
```

## 2. Clone dự án kèm thư viện

```bash
git clone --recursive https://github.com/hungsecc/Foundry-Fundme.git
cd Foundry-Fundme
```

Lỡ clone thiếu `--recursive` thì chạy thêm `forge install` để tải thư viện.

## 3. Build và test

Không cần ví, không cần file `.env`.

```bash
make build
forge test
```

Kết quả đúng: **11 tests passed**. Một cảnh báo `block-timestamp` ở `PriceConverter.sol` là bình thường: đó là phần chống giá cũ, giữ có chủ ý.

## 4. Chạy thử trên chuỗi local (tuỳ chọn)

Terminal 1:

```bash
anvil
```

Anvil in ra 10 ví test kèm private key. Terminal 2:

```bash
forge script script/DeployFundMe.s.sol:DeployFundMe --rpc-url http://127.0.0.1:8545 --private-key <private key anvil in ra> --broadcast
```

## 5. Deploy lên Sepolia (tuỳ chọn)

Cần chuẩn bị bằng **tài khoản riêng của bạn**:

- RPC Sepolia (đăng ký Alchemy hoặc Infura)
- Một ví test có Sepolia ETH (xin ở faucet)
- API key Etherscan (chỉ cần nếu muốn verify mã nguồn)

Tạo file `.env` từ file mẫu rồi điền giá trị:

```bash
cp .env.example .env
```

Deploy:

```bash
make deploy-sepolia          # chỉ deploy
make deploy-sepolia-verify   # deploy + đăng mã nguồn lên Etherscan
```

Etherscan đôi khi xử lý verify chậm. Nếu báo `Pending in queue` rồi lỗi thì contract **vẫn đã deploy thành công**, chỉ là verify chưa xong; mở trang contract trên Etherscan để kiểm tra lại sau.

## 6. Nạp / rút thử (tuỳ chọn)

Phải deploy trước (bước 5): script tự tìm contract mới nhất mà chính bạn đã deploy trên mạng đó.

```bash
source .env
forge script script/Interactions.s.sol:FundFundMe --rpc-url $RPC_URL --private-key $PRIVATE_KEY --broadcast
forge script script/Interactions.s.sol:WithdrawFundMe --rpc-url $RPC_URL --private-key $PRIVATE_KEY --broadcast
```

- `FundFundMe` gửi 0.1 ETH vào contract.
- `WithdrawFundMe` chỉ chạy được với ví đã deploy contract (chủ hợp đồng).

## Lưu ý bảo mật

- **Không bao giờ commit file `.env`** (đã có trong `.gitignore`).
- Mỗi người dùng ví và API key của riêng mình, không dùng chung.
