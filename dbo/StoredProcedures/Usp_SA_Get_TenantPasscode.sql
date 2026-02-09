CREATE PROCEDURE [Usp_SA_Get_TenantPasscode]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 11-08-2022
-- Description:	Insert Tenant Passcode Data
-- History =============================================
/*	NAME			DATE			DESCRIPTION
	Suchit			14-08-22		Passcode Added
*/
-- =============================================
@Passcode AS varchar(6) = NULL,
@Email varchar(250) = NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	
		IF(@Email IS NULL)
		BEGIN
			SET @Email = (SELECT TOP 1 Email FROM [dbo].[TenantPasscode] WITH (NOLOCK) WHERE Passcode = @Passcode);
		END;

		SELECT TOP 1 [TenantPasscodeId]
		      ,[TenantMasterId]
		      ,[FirstName]
		      ,[LastName]
		      ,[Email]
		      ,[Passcode]
		      ,[PasscodeDate]
		FROM [dbo].[TenantPasscode] WITH (NOLOCK)
		WHERE Email = @Email
		ORDER BY PasscodeDate DESC
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

