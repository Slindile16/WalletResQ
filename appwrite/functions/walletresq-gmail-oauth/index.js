export default async ({ req, res }) => {
  if (req.method === "GET") {
    return res.json({
      success: true,
      service: "WalletResQ Gmail OAuth",
      status: "ready-for-configuration"
    });
  }

  return res.json(
    { success: false, message: "Method not supported" },
    405
  );
};
