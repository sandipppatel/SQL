
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 20-04-2021
-- Description:	Insert IpRequest Txn Data
-- EXEC Usp_SC_IU_IpRequestTxn 0, '191.168.0.1', '2021-04-20 11:10 PM', 'JobSeeker Registration'
-- =============================================
CREATE PROCEDURE[Usp_SC_IU_IpRequestTxn] @IpRequestTxnId AS INT = 0,
@IpAddress AS NVARCHAR(50) = NULL, 
@CallMethod AS NVARCHAR(500) = NULL
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION;
		INSERT INTO IpRequestTxn ([IpAddress]
		, [RequestedDateTime]
		, [CallMethod])
			VALUES (@IpAddress, GETDATE(), @CallMethod)
		COMMIT TRANSACTION;

		SET @IpRequestTxnId = IDENT_CURRENT('IpRequestTxn');

		SELECT
			@IpRequestTxnId;
	END TRY
	BEGIN CATCH
		IF @@trancount > 0
			ROLLBACK TRANSACTION;
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

