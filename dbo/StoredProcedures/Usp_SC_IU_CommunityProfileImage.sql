
CREATE PROCEDURE[Usp_SC_IU_CommunityProfileImage]
-- =============================================
-- Author		: Aravindhan
-- Create date	: 13-JAN-2023
-- Description	: Insert or Update community member Profile pic
-- =============================================
@CommunityMemberID INT=0
,@FileName VARCHAR(300)=NULL
,@FileContent VARBINARY(max) =NULL
,@FileType VARCHAR(255) =NULL
,@FileExtension VARCHAR(10)=NULL
,@PictureTypeID INT =0
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		
				 DECLARE @ID INT=0,
				 @CommunityFileObjectID INT=0,
				 @CommunityMemberProfileID INT=0
		


				 SELECT @CommunityFileObjectID = 	(SELECT CFOM.CommunityFileObjectID					 
							   FROM [dbo].[CommunityFileObjectMaster] CFOM  WITH(NOLOCK)
							   INNER JOIN CommunityMemberProfilePic CMPP WITH(NOLOCK) 
									 ON CMPP.CommunityFileObjectID = CFOM.CommunityFileObjectID
							   INNER JOIN CommunityMemberProfile CMP WITH(NOLOCK)
									 ON CMP.CommunityMemberProfileID =  CMPP.CommunityMemberProfileID
							   INNER JOIN CommunityMemberMaster CMM WITH(NOLOCK)
									 ON  CMM.CommunityMemberID = CMP.CommunityMemberID
								WHERE CMP.CommunityMemberID=@CommunityMemberID
										AND CMPP.PictureType =  @PictureTypeID)

				 SELECT @CommunityMemberProfileID = 	(SELECT CMP.CommunityMemberProfileID			 
							   FROM CommunityMemberProfile CMP WITH(NOLOCK)			   				 
								WHERE CMP.CommunityMemberID=@CommunityMemberID )

				IF @CommunityFileObjectID IS NOT NULL  
					AND EXISTS(SELECT 1 FROM CommunityFileObjectMaster WITH(NOLOCK) WHERE CommunityFileObjectID = @CommunityFileObjectID
						AND EXISTS(SELECT 1 FROM CommunityMemberProfilePic WITH(NOLOCK) WHERE PictureType = @PictureTypeID)
					
					)
					BEGIN
						UPDATE CommunityFileObjectMaster
							SET ObjectFileName=@FileName
								,ObjectFileExtension=@FileExtension
								,ObjectFileType=@FileType
								,ObjectFileContent=@FileContent														
						WHERE CommunityFileObjectID = @CommunityFileObjectID
						SET @ID=@CommunityFileObjectID

						UPDATE CommunityMemberProfilePic
							SET ModifiedDate = GetDate()
								
							WHERE CommunityFileObjectID = @CommunityFileObjectID AND PictureType = @PictureTypeID
					END 
					
				ELSE

				BEGIN
						INSERT INTO CommunityFileObjectMaster(ObjectFileName,ObjectTypeID,ObjectFileExtension,ObjectFileType,ObjectFileContent)
						VALUES(@FileName,1,@FileExtension,@FileType,@FileContent)
						SET  @CommunityFileObjectID=IDENT_CURRENT('CommunityFileObjectMaster')
											 

						INSERT INTO CommunityMemberProfilePic(CommunityMemberProfileID,CommunityFileObjectID,CreatedDate,PictureType)
						VALUES(@CommunityMemberProfileID,@CommunityFileObjectID,GETDATE(),@PictureTypeID)

						SET @ID=@CommunityFileObjectID
					END
								
			SELECT @ID
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

