

CREATE PROCEDURE  [Usp_SC_JobSeeker_IU_CandidateProfileImage]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 20 SEPT 2022
-- Description	: Insert or Update candidate Profile pic
-- =============================================
@CandidateProfileImageID INT=0
,@CandidateID INT=0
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
		
		
		IF(@CandidateID>0)
			BEGIN
				IF NOT EXISTS(SELECT 1 FROM CandidateProfileImage WITH(NOLOCK) WHERE CandidateID=@CandidateID)
					BEGIN
						INSERT INTO CandidateProfileImage(CandidateID,FileName,FileExtension,FileType,FileContent,CreatedDate,CompanyID)
						VALUES(@CandidateID,@FileName,@FileExtension,@FileType,@FileContent,GETDATE(),@CompanyID)
						SET  @ID=IDENT_CURRENT('CandidateProfileImage')
					END
				ELSe
					BEGIN
						UPDATE CandidateProfileImage
							SET FileName=@FileName
								,FileExtension=@FileExtension
								,FileType=@FileType
								,FileContent=@FileContent								
						WHERE CandidateID=@CandidateID 
						SET @ID=@CandidateID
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

