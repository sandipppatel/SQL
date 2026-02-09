
CREATE PROCEDURE [Usp_SC_Get_Comm_MemberProfileImage]
-- =============================================
-- Author		: Aravindhan
-- Create date	: 12 JAN 2023
-- Description	: Get community member Profile pic
 --select top 2 * from CommunityMemberProfile
 --select top 2 * from CommunityMemberProfilePic
 -- select top 2 * from CommunityFileObjectMaster
  
-- =============================================
@CommunityMemberID INT=0
,@PictureType INT = 0
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY			
		SELECT 
			[ObjectTypeID]
		  ,[ObjectFileName] AS FileName
		  ,[ObjectFileType] AS FileType
		  ,[ObjectFileExtension] AS FileExtension
		  ,[ObjectFileContent] AS FileContent
	   FROM [dbo].[CommunityFileObjectMaster] CFOM  WITH(NOLOCK)
	   INNER JOIN CommunityMemberProfilePic CMPP WITH(NOLOCK) 
			 ON CMPP.CommunityFileObjectID = CFOM.CommunityFileObjectID
	   INNER JOIN CommunityMemberProfile CMP WITH(NOLOCK)
			 ON CMP.CommunityMemberProfileID =  CMPP.CommunityMemberProfileID
	   INNER JOIN CommunityMemberMaster CMM WITH(NOLOCK)
			 ON  CMM.CommunityMemberID = CMP.CommunityMemberID
		WHERE CMP.CommunityMemberID=@CommunityMemberID AND CMPP.PictureType = @PictureType
								
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

