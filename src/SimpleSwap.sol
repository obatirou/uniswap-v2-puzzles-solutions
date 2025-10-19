// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import "./interfaces/IUniswapV2Pair.sol";
import "./interfaces/IERC20.sol";

contract SimpleSwap {
    /**
     *  PERFORM A SIMPLE SWAP WITHOUT ROUTER EXERCISE
     *
     *  The contract has an initial balance of 1 WETH.
     *  The challenge is to swap any amount of WETH for USDC token using the `swap` function
     *  from USDC/WETH pool.
     *
     */
    function performSwap(address pool, address weth, address) public {
        /**
         *     swap(uint256 amount0Out, uint256 amount1Out, address to, bytes calldata data);
         *
         *     amount0Out: the amount of USDC to receive from swap.
         *     amount1Out: the amount of WETH to receive from swap.
         *     to: recipient address to receive the USDC tokens.
         *     data: leave it empty.
         */

        // transfer WETH to the pool
        uint256 amountIn = IERC20(weth).balanceOf(address(this));
        require(IERC20(weth).transfer(pool, amountIn), "Transfer failed");

        // calculate the amount of USDC to receive from swap
        // using the Uniswap v2 formula: (amountIn * reserveOut) / (reserveIn + amountIn)
        // with 0.3% fee for liquidity providers
        (uint256 reserveOut, uint256 reserveIn,) = IUniswapV2Pair(pool).getReserves();
        uint256 amountInWithFee = amountIn * 997;
        uint256 numerator = amountInWithFee * uint256(reserveOut);
        uint256 denominator = uint256(reserveIn) * 1000 + amountInWithFee;
        uint256 amountOut = numerator / denominator;
        IUniswapV2Pair(pool).swap(amountOut, 0, address(this), "");
    }
}
