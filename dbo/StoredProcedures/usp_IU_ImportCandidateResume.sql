CREATE PROCEDURE [usp_IU_ImportCandidateResume]
--================================================
--	Author		: Sunil Jadhav
--	Created On	: 26 May 2022
--	Description	: Import Candidate Resume 
--================================================
--DECLARE
@CandidateId   INT              = 0,
@ResumeHTML    NVARCHAR (MAX)   = N'',     
@Extension     VARCHAR (10)     ='', 
@FileType      VARCHAR (255)    ='', 
@ResumeBinary  varbinary (MAX)  = null
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		 
   DECLARE @ResumeLabel varchar (255) = (SELECT concat (FirstName, '_',LastName,'_',@Extension ) from CandidateMaster With (Nolock) WHERE CandidateID=@CandidateID)

   IF @ResumeHTML <> N'' AND @ResumeHTML is not null
   BEGIN
	IF NOT EXISTS (SELECT 1 FROM CandidateResume WITH (NOLOCK) WHERE CandidateID = @CandidateID) 
          BEGIN
		  --PRINT 'Insert Statment'


	            INSERT INTO [dbo].CandidateResume( 
                                                    ResumeLabel,
                                                    ResumeContent,
                                                    CreatedDate,
                                                    CandidateID,
                                                    CompanyID
	            								  )
                                         VALUES (
	            	                              @ResumeLabel,
	            	                              CAST( @ResumeHTML as VARCHAR(max)),
												  --'HTML Resume',
	            	                              GETDATE(),
	            	                              @CandidateID,
	            								  1
	            	                             )
         END
			ELSE IF EXISTS (SELECT 1 FROM CandidateResume WITH (NOLOCK) WHERE CandidateID = @CandidateID ) 
			BEGIN 
			--PRINT 'Update Statment'																					
				Update [dbo].CandidateResume 
				SET  ResumeLabel=@ResumeLabel,                      
					ResumeContent=  CAST( @ResumeHTML as VARCHAR(max)),
					CreatedDate= GETDATE()
				WHERE CandidateID = @CandidateID
		    END
   END
     
	 
	 -----------   insert into CandidateResume
	IF @ResumeBinary <> '' and  @ResumeBinary is not null
	BEGIN
		IF NOT EXISTS (SELECT 1 FROM SubmissionResume WITH (NOLOCK) WHERE CandidateID = @CandidateID) 
		BEGIN
		      INSERT INTO [dbo].SubmissionResume (
                                                    CandidateID,
                                                    [FileName],
                                                    FileExtension,
                                                    FileType,
                                                    FileContent,
                                                    CreatedBy,
                                                    CreatedDate,
                                                    ModifiedBy,
                                                    ModifiedDate,
                                                    CompanyID,
                                                    IsActive
												 )
                                         VAlUES (
										         @CandidateID,
												 @ResumeLabel,
												 @Extension,
												 @FileType,
												 @ResumeBinary,
												 55,
												 GETDATE(),
												 NULL,
												 NULL,
												 1,
												 1
										        )

		 END	      
 			ELSE IF  EXISTS (SELECT 1 FROM SubmissionResume WITH (NOLOCK) WHERE CandidateID = @CandidateID )  
			BEGIN 
				  Update [dbo].SubmissionResume 
				       SET  [FileName]= @ResumeLabel,                      
				       	    FileExtension= @Extension,
				       	    FileType= @FileType ,
				       	    FileContent= @ResumeBinary,
							ModifiedDate =GETDATE()
				       WHERE CandidateID = @CandidateID
			END
	END

         SELECT @CandidateID
        SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling

	END CATCH;
END

GO

