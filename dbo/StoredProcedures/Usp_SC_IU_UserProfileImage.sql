
CREATE PROCEDURE[Usp_SC_IU_UserProfileImage]
-- =============================================
-- Author		: Aravindhan
-- Create date	: 19 OCT 2022
-- Description	: Insert or Update user Profile pic
-- =============================================
@CandidateProfileImageID INT=0
,@UserID INT=0
,@FileName VARCHAR(300)=NULL
,@FileContent VARBINARY(max) =NULL
,@FileType VARCHAR(255) =NULL
,@FileExtension VARCHAR(10)=NULL
,@CompanyID INT=1
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		
		DECLARE @ID INT=0
		
		
		IF(@UserID>0)
			BEGIN
				IF NOT EXISTS(SELECT 1 FROM UserProfileImage WITH(NOLOCK) WHERE UserID=@UserID)
					BEGIN
						INSERT INTO UserProfileImage(UserID,FileName,FileExtension,FileType,FileContent,CreatedDate,CompanyID)
						VALUES(@UserID,@FileName,@FileExtension,@FileType,@FileContent,GETDATE(),@CompanyID)
						SET  @ID=IDENT_CURRENT('UserProfileImage')
					END
				ELSe
					BEGIN
						UPDATE UserProfileImage
							SET FileName=@FileName
								,FileExtension=@FileExtension
								,FileType=@FileType
								,FileContent=@FileContent								
						WHERE UserID=@UserID 
						SET @ID=@UserID
					END 
			END
			SELECT @ID
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

