
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 22-04-2021
-- Description: IU bloack list IP Address
-- =============================================
CREATE PROCEDURE[Usp_SC_IU_IPBlackListMaster]
@IpBlacklistID AS INT = 0,
@IpAddress AS NVARCHAR(50) = NULL,
@Email AS NVARCHAR(128) = NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	IF NOT EXISTS (SELECT TOP 1 * FROM IPBlackListMaster IBM WITH(NOLOCK) WHERE IBM.IPAddress = @IpAddress)
	BEGIN
		BEGIN TRANSACTION;
		INSERT INTO [dbo].[IPBlackListMaster]
           ([IPAddress]
           ,[EmailAddress]
           ,[CreateDate])
     VALUES
           (@IpAddress
           ,@Email
           ,GETDATE())
		COMMIT TRANSACTION;	
		
		SET @IpBlacklistID = IDENT_CURRENT('IPBlackListMaster');			
	END;
	ELSE
	BEGIN
		SET @IpBlacklistID = (SELECT TOP 1 IpBlacklistID FROM IPBlackListMaster IBM WITH(NOLOCK) WHERE IBM.IPAddress = @IpAddress);
	END;

	SELECT @IpBlacklistID;

	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

