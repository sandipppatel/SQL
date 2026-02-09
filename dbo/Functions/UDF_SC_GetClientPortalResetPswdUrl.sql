-- DROP FUNCTION UDF_SC_GetClientPortalResetPswdUrl
-- =============================================
-- Author:		Brett Wertz
-- Create date: 2025-01-28
-- Description:	Get the Client Portal Reset Password URL for the input email address
-- dbo.udf_SC_GetClientPortalResetPswdUrl 'john.doe@yopmail.com'
-- =============================================
CREATE FUNCTION [dbo].[UDF_SC_GetClientPortalResetPswdUrl]
(
	-- Add the parameters for the function here
	@InputEmail VARCHAR(200)
)
RETURNS VARCHAR(MAX)
AS
BEGIN
	DECLARE @Domain VARCHAR(200) = NULL,
		@Folder VARCHAR(20) = NULL,
		@EmailLower VARCHAR(200) = LOWER(@InputEmail);

	--Check to see if the http is added to the Host and, if not, add it accordingly.
    SELECT @Domain = CASE WHEN Host NOT LIKE 'http%' THEN CONCAT('https://',Host) ELSE Host END
	FROM TenantMaster TM WITH (NOLOCK)
	INNER JOIN CandidateMaster CM WITH (NOLOCK) ON TM.TenantMasterID = CM.TenantMasterID
	WHERE @EmailLower = LOWER(CM.Email);
							
	-- Return the result of the function
	RETURN (
		SELECT [Url] = CONCAT(@Domain, '/resetpassword?token=', [dbo].UrlEncode(TKN.Token), '&logintype=2')
			FROM TenantMaster TM WITH (NOLOCK)
			INNER JOIN CandidateMaster CM WITH (NOLOCK) ON TM.TenantMasterID = CM.TenantMasterID
			INNER JOIN EmailForgotPasswordToken TKN WITH (NOLOCK) ON @EmailLower = LOWER(TKN.Email)
			WHERE @EmailLower = LOWER(CM.Email)
	)

END

GO

