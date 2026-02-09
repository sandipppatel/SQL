
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 09-02-2022
-- Description:	 Get Community Member Details
-- EXEC Usp_SC_GetCommunityMember 'tt13@rangam.com'
-- =============================================
CREATE PROCEDURE[Usp_SC_GetCommunityMember]
@Email   VARCHAR(150) = ''
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 SELECT TOP 1 cmm.CommunityMemberID FROM CommunityMemberMaster cmm WITH(NOLOCK)
			WHERE Email = @Email
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

