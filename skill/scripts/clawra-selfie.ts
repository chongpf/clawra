/**
 * Clawra Visual Capabilities
 *
 * Integrates with seedream.sh (image) and seedance.sh (video) scripts
 * to generate visual content and send it via OpenClaw.
 *
 * Usage:
 *   npx ts-node clawra-selfie.ts "<context>" "<channel>" ["<type>"]
 *
 * Arguments:
 *   context       - Description of what to generate
 *   channel       - Target channel (required) e.g., #general, @user
 *   type          - Type of content: "image" (default) or "video"
 *
 * Example:
 *   npx ts-node clawra-selfie.ts "wearing a cowboy hat" "#general"
 *   npx ts-node clawra-selfie.ts "dancing in the rain" "#general" "video"
 */

import { exec } from "child_process";
import { promisify } from "util";

const execAsync = promisify(exec);

// Types
interface GenerateAndSendOptions {
  context: string;
  channel: string;
  type?: "image" | "video";
}

interface Result {
  success: boolean;
  channel: string;
  context: string;
  type: "image" | "video";
}

/**
 * Run a shell script and handle output
 */
async function runScript(scriptPath: string, ...args: string[]): Promise<void> {
  const cmd = `${scriptPath} ${args.map(arg => `"${arg}"`).join(" ")}`;
  console.log(`[INFO] Running: ${cmd}`);
  
  try {
    const { stdout, stderr } = await execAsync(cmd);
    if (stdout) {
      console.log(stdout);
    }
    if (stderr) {
      console.error(`[ERROR] ${stderr}`);
    }
  } catch (error) {
    console.error(`[ERROR] Script execution failed: ${(error as Error).message}`);
    throw error;
  }
}

/**
 * Main function: Generate content and send to channel
 */
async function generateAndSend(options: GenerateAndSendOptions): Promise<Result> {
  const {
    context,
    channel,
    type = "image",
  } = options;

  console.log(`[INFO] Generating ${type} content...`);
  console.log(`[INFO] Context: ${context}`);
  console.log(`[INFO] Channel: ${channel}`);

  // Determine which script to use
  const scriptPath = type === "video" ? "./seedance.sh" : "./seedream.sh";
  
  // Check if script exists
  try {
    await execAsync(`ls -la ${scriptPath}`);
  } catch {
    throw new Error(`${scriptPath} not found. Make sure it's in the same directory.`);
  }

  // Make script executable
  await execAsync(`chmod +x ${scriptPath}`);

  // Run the appropriate script
  if (type === "video") {
    await runScript(scriptPath, context, channel);
  } else {
    await runScript(scriptPath, context, channel, "auto");
  }

  console.log(`[INFO] Done! ${type} sent to ${channel}`);

  return {
    success: true,
    channel,
    context,
    type,
  };
}

// CLI entry point
async function main() {
  const args = process.argv.slice(2);

  if (args.length < 2) {
    console.log(`
Usage: npx ts-node clawra-selfie.ts <context> <channel> [type]

Arguments:
  context       - Description of what to generate (required)
  channel       - Target channel (required) e.g., #general, @user
  type          - Type of content: 'image' (default) or 'video'

Examples:
  npx ts-node clawra-selfie.ts "wearing a cowboy hat" "#general"
  npx ts-node clawra-selfie.ts "dancing in the rain" "#general" "video"
`);
    process.exit(1);
  }

  const [context, channel, type = "image"] = args;

  if (type !== "image" && type !== "video") {
    console.error(`[ERROR] Invalid type: ${type}. Must be 'image' or 'video'.`);
    process.exit(1);
  }

  try {
    const result = await generateAndSend({
      context,
      channel,
      type: type as "image" | "video",
    });

    console.log("\n--- Result ---");
    console.log(JSON.stringify(result, null, 2));
  } catch (error) {
    console.error(`[ERROR] ${(error as Error).message}`);
    process.exit(1);
  }
}

// Export for module use
export {
  generateAndSend,
  GenerateAndSendOptions,
  Result,
};

// Run if executed directly
if (require.main === module) {
  main();
}
