
CREATE PROCEDURE [Usp_SC_Get_CommunityMemberMaster_ByEmail]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 21-10-2021
-- Description:	Get community member by email
-- EXEC Usp_Get_CommunityMemberMaster_ByEmail 's3@rangam.com'
-- =============================================
@Email AS varchar(150) = ''
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT TOP 1 cmm.CommunityMemberID, cmm.Email 
		FROM CommunityMemberMaster cmm WITH(NOLOCK) 
		WHERE cmm.Email = @Email
	END TRY
	BEGIN CATCH
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

