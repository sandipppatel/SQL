


CREATE PROCEDURE [Usp_IU_CandidateBackGroundCheck]
-- =============================================
--	Author		: Nehal
--	Created On	: 01/06/2015
--	Description	: [Usp_IU_CandidateBackGroundCheck]
--	Parameters	: EXEC Usp_IU_CandidateBackGroundCheck 0, null,'TEST','.TXT','TEXT',0,124125
-- =============================================
--For uploading background check file
	 @CandidateBackGroundCheckID int = 0
	,@BackGroundCheckDocument varbinary(max)=null 
	,@FileName varchar(300) =null
	,@FileExtension varchar(10) =null
	,@FileType varchar(255) =null
	,@ProspectiveID int = 0	
	,@CandidateID int = 0
  --,@CreatedDate Datetime = This would be GetDate

AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ID INT
			IF (EXISTS (SELECT 1 FROM ProspectiveMaster WITH(NOLOCK) WHERE ProspectiveID=@ProspectiveID)--CHECK FOR FK
					AND EXISTS (SELECT 1 FROM CandidateMaster WITH(NOLOCK) WHERE CandidateID=@CandidateID)--CHECK FOR FK
					AND @BackGroundCheckDocument IS NOT NULL
					AND @FileName IS NOT NULL
					AND @FileExtension IS NOT NULL
					AND @FileType IS NOT NULL)
				BEGIN
					--IF (@CandidateBackGroundCheckID = 0)
					IF(NOT EXISTS(SELECT 1 
									FROM [dbo].CandidateBackGroundCheck
									WHERE ProspectiveID = @ProspectiveID)
						)
						BEGIN							
							INSERT INTO [dbo].CandidateBackGroundCheck
							(
								CandidateID,
								BackGroundCheckDocument,
								[FileName],
								FileExtension,
								FileType,
								CreatedDate,
								ProspectiveID
							)
							VALUES
							(
								@CandidateID,
								@BackGroundCheckDocument,
								RTRIM(LTRIM(Replace(@FileName,',',''))),
								RTRIM(LTRIM(@FileExtension)),
								RTRIM(LTRIM(@FileType)),
								GETDATE(),
								@ProspectiveID
							)				
							SET @ID = IDENT_CURRENT('CandidateBackGroundCheck') 						
						END	
				--This code will go in Candidate - Background Check tab for EDIT
					ELSE
						BEGIN				
							UPDATE [dbo].CandidateBackGroundCheck
								SET	CandidateID = @CandidateID,
									BackGroundCheckDocument = @BackGroundCheckDocument,
									[FileName] = RTRIM(LTRIM(Replace(@FileName,',',''))),
									FileExtension = RTRIM(LTRIM(@FileExtension)),
									FileType = RTRIM(LTRIM(@FileType)),
									CreatedDate = GETDATE(),
									ProspectiveID = @ProspectiveID
								WHERE ProspectiveID = @ProspectiveID
								--WHERE CandidateBackGroundCheckID = @CandidateBackGroundCheckID
							SET @ID = @CandidateBackGroundCheckID
						END
					
				END
		Select @ID
SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

