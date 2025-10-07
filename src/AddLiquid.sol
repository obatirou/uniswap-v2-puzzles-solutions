// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import "./interfaces/IUniswapV2Pair.sol";
import "./interfaces/IERC20.sol";

contract AddLiquid {
    /**
     *  ADD LIQUIDITY WITHOUT ROUTER EXERCISE
     *
     *  The contract has an initial balance of 1000 USDC and 1 WETH.
     *  Mint a position (deposit liquidity) in the pool USDC/WETH to msg.sender.
     *  The challenge is to provide the same ratio as the pool then call the mint function in the pool contract.
     *
     */
    function addLiquidity(address usdc, address weth, address pool, uint256 usdcReserve, uint256 wethReserve) public {
        IUniswapV2Pair pair = IUniswapV2Pair(pool);

        // Token 0 is USDC, Token 1 is WETH
        uint256 balanceUSDC = IERC20(usdc).balanceOf(address(this));
        uint256 balanceWETH = IERC20(weth).balanceOf(address(this));
        (uint256 amountUSDC, uint256 amountWETH) =
            _calculateDepositAmounts(balanceUSDC, balanceWETH, usdcReserve, wethReserve);

        // transfer the calculated amount of USDC and WETH to the pool
        // safeTransfer should be used in production
        require(IERC20(usdc).transfer(pool, amountUSDC), "Transfer failed");
        require(IERC20(weth).transfer(pool, amountWETH), "Transfer failed");

        // mint the liquidity to the sender
        pair.mint(msg.sender);
    }

    // Try to deposit the maximum amount of USDC
    // If the amount of WETH is not enough, deposit the maximum amount of WETH
    // In production, amountMin should be set to avoid slippage and compared to the actual amount of USDC or WETH deposited
    function _calculateDepositAmounts(
        uint256 balanceUSDC,
        uint256 balanceWETH,
        uint256 usdcReserve,
        uint256 wethReserve
    ) internal pure returns (uint256 amountUSDC, uint256 amountWETH) {
        if (usdcReserve == 0 && wethReserve == 0) {
            // pool is empty
            amountUSDC = balanceUSDC;
            amountWETH = balanceWETH;
        } else {
            // pool is not empty
            // Price is ratio of reserves, to keep the ratio, amounts also need to be in the same ratio
            // So amountUSDC / amountWETH = usdcReserve / wethReserve
            // By doing a cross product, we can get the amount of WETH to deposit or USDC to deposit
            amountWETH = balanceUSDC * wethReserve / usdcReserve;
            if (amountWETH <= balanceWETH) {
                (amountUSDC, amountWETH) = (balanceUSDC, amountWETH);
            } else {
                amountUSDC = balanceWETH * usdcReserve / wethReserve;
                (amountUSDC, amountWETH) = (amountUSDC, balanceWETH);
            }
        }
    }
}
