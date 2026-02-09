CREATE PROCEDURE [USP_Import_CaseWorkerResumeToSourcePros]
	-- =============================================
	-- Author		: Haresh Kyada &  Sandip patel
	-- Create date	: 15-02-2017
	-- Description	: Insert CASE WORKER UPLOADED  VETERAN'S RESUME FILE
	-- =============================================
	-- Add the parameters for the stored procedure here		
@VeteranUserID int=0
,@CaseWorkerUploadedDocumentName varchar(300) = NULL
,@CaseWorkerUploadedDocumentType VARCHAR(255) = NULL
,@CaseWorkerUploadedDocumentContent  VARBINARY(MAX)= NULL
,@CaseWorkerUploadedDocumentExtension VARCHAR(10)= NULL
,@CaseWorkerUploadedDocumentHTMLContent  VARCHAR(MAX)= NULL  ----------FOR HTML FORMAT RESUME
,@ResumeContent VARCHAR(max) = NULL		--------- FOR PLAIN FORMAT RESUME	
,@DocumentComments VARCHAR(500)=NULL			
AS
BEGIN
	BEGIN TRY
		---SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;
	
		--------- RESUME FILE----------------
			IF @VeteranUserID <> 0
				BEGIN
 
							--------------------------- CASE WORKER UPLOADED THE RESUME. ------------------------
							IF (@CaseWorkerUploadedDocumentContent IS NOT NULL OR @CaseWorkerUploadedDocumentHTMLContent IS NOT NULL )
								BEGIN
									IF ( 
										NOT EXISTS ( SELECT 1 FROM CaseWorkerUploadedResume WITH (NOLOCK)
											WHERE   UserID = @VeteranUserID
										))
										BEGIN

											INSERT INTO [dbo].[CaseWorkerUploadedResume]
													   ([UserID]
													   ,[DocumentName]
													   ,[DocumentType]
													   ,[DocumentExtension]
													   ,[DocumentContent]
													   ,[DocumentHTMLContent]
													   ,[DocumentComments])
												 VALUES
													   (@VeteranUserID
													   ,@CaseWorkerUploadedDocumentName 
													   ,@CaseWorkerUploadedDocumentType
													   ,@CaseWorkerUploadedDocumentExtension
													   ,@CaseWorkerUploadedDocumentContent
													   ,@CaseWorkerUploadedDocumentHTMLContent
													   ,@DocumentComments)

										END
									ELSE
										BEGIN
										IF (@CaseWorkerUploadedDocumentContent IS NOT NULL )
											BEGIN
												UPDATE [dbo].[CaseWorkerUploadedResume] 
												SET DocumentName=@CaseWorkerUploadedDocumentName
													,DocumentType=@CaseWorkerUploadedDocumentType
													,DocumentExtension=@CaseWorkerUploadedDocumentExtension
													,DocumentContent=@CaseWorkerUploadedDocumentContent
													,DocumentHTMLContent = @CaseWorkerUploadedDocumentHTMLContent
													,DocumentComments=@DocumentComments
													WHERE UserID = @VeteranUserID
											END
										ELSE
											BEGIN
												UPDATE [dbo].[CaseWorkerUploadedResume] 
													SET DocumentHTMLContent = @CaseWorkerUploadedDocumentHTMLContent
														,DocumentComments=@DocumentComments
														WHERE UserID = @VeteranUserID
											END
										END
								END
						 
				END
		--------END OF RESUME FILE -----------------------
		-------- Candidate Resume ------------------------
		DECLARE @CandidateID int = 0 , @CaseWorkerId int = 0 , @Createddate Datetime = NULL
		Select @CandidateID = CandidateID, @CaseWorkerId = CreatedBy , @Createddate = CreatedDate from CandidatePortal 
			Where  EXISTS (Select 1 from VeteranUserMaster Where VeteranUserID = @VeteranUserID AND PortalResumeID = VeteranUniqueID)
			
	
		 
			------ADD/UPDATE CANDIDATERESUME------------------------
				IF NOT EXISTS (
						SELECT 1
						FROM CandidateResume WITH (NOLOCK)
						WHERE CandidateID = @CandidateID
						)
				BEGIN
					--insert
					INSERT INTO [dbo].CandidateResume (
						ResumeLabel
						,ResumeContent
						,CreatedDate
						,CandidateID
						)
					VALUES (
						RTRIM(LTRIM(@CaseWorkerUploadedDocumentName))
						,@ResumeContent
						,@CreatedDate
						,@CandidateID
						)
				END
				ELSE
				BEGIN
					UPDATE [dbo].CandidateResume
					SET ResumeLabel = RTRIM(LTRIM(@CaseWorkerUploadedDocumentName))
						,ResumeContent = @ResumeContent
						,CreatedDate = @CreatedDate
					WHERE CandidateID = @CandidateID
				END


			------ADD/UPDATE DISPLAY CANDIDATE RESUME------------------------

				IF (@CaseWorkerUploadedDocumentHTMLContent IS NOT NULL )
					BEGIN
							IF(	NOT EXISTS (
									SELECT 1
										FROM DisplayCandidateResume WITH(NOLOCK)
										WHERE CandidateID = @CandidateID 
										)
									)
							BEGIN
									INSERT INTO [dbo].DisplayCandidateResume
											   ([CandidateID]
											   ,[HTMLResumeContent]
											   )
										 VALUES
											   (@CandidateID
											   ,@CaseWorkerUploadedDocumentHTMLContent)

							END
						ELSE
							BEGIN 
									UPDATE [dbo].DisplayCandidateResume
										SET  [HTMLResumeContent] = @CaseWorkerUploadedDocumentHTMLContent
									WHERE CandidateID = @CandidateID  
							END
					END
		-------- Candidate Resume ------------------------
		
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

