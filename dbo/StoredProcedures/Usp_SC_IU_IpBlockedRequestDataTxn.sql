
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 22-04-2021
-- Description:	Insert data for XSS Attack
-- =============================================
CREATE PROCEDURE[Usp_SC_IU_IpBlockedRequestDataTxn]
@IpBlockedRequestDataTxnId AS INT = 0,
@CallMethod AS NVARCHAR(500) = NULL,
@RequestData AS NVARCHAR(MAX) = NULL,
@BrowserData AS NVARCHAR(MAX) = NULL,
@Email AS NVARCHAR(128) = NULL,
@IpAddress AS NVARCHAR(50) = NULL,
@XSSProtectionTypeId AS INT = 0,
@XSSProtectionDetails AS NVARCHAR(MAX) = NULL,
@Notes AS NVARCHAR(MAX) = NULL,
@TenantMasterId AS INT = NULL

AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION;
		INSERT INTO [dbo].[IpBlockedRequestDataTxn] ([CallMethod]
		, [RequestData]
		, [BrowserData]
		, [Email]
		, [IpAddress]
		, [XSSProtectionTypeId]
		, [XSSProtectionDetails]
		, [Notes]
		, [BlockedDateTime]
		, [TenantMasterId])
			VALUES (@CallMethod, @RequestData, @BrowserData, @Email, @IpAddress, @XSSProtectionTypeId, @XSSProtectionDetails, @Notes, GETDATE(), @TenantMasterId)
		COMMIT TRANSACTION;

		SET @IpBlockedRequestDataTxnId = IDENT_CURRENT('IpBlockedRequestDataTxn');

		SELECT
			@IpBlockedRequestDataTxnId;
	END TRY
	BEGIN CATCH
		IF @@trancount > 0
			ROLLBACK TRANSACTION;
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

