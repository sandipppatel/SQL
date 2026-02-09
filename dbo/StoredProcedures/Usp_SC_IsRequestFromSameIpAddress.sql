
CREATE PROCEDURE[Usp_SC_IsRequestFromSameIpAddress] 
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 21-04-2021
-- Description:	<Description,,>
-- EXEC Usp_SC_IsRequestFromSameIpAddress '191.168.0.1', 'Registraion' 
-- Revised: Nevish 04-07-2022, Add IsDelete field related changes
-- =============================================
@IpAddress AS NVARCHAR(50) = NULL,
@CallMethod AS NVARCHAR(500)
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
	IF EXISTS(
	SELECT 1 IpBlacklistID FROM IPBlackListMaster WITH (NOLOCK)
	  WHERE IPAddress = @IPAddress AND ISNULL(IsDelete,0) = 1 
	  )
	  BEGIN
	  SELECT 0 AS Result;
			END;
			ELSE
			BEGIN
			SELECT
			CASE
				WHEN (SELECT
							COUNT(IpRequestTxnId)
						FROM [dbo].[IpRequestTxn] WITH (NOLOCK)
						WHERE IPAddress = @IpAddress
						AND CallMethod = @CallMethod
						AND RequestedDateTime >= DATEADD(MINUTE, -15, GETDATE()))
					>= 3 THEN CAST(1 AS BIT)
				ELSE CAST(0 AS BIT)
			END AS Result;
			END;
	END TRY
	BEGIN CATCH 
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

