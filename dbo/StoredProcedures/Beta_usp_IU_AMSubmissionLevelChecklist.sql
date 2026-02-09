CREATE PROCEDURE [Beta_usp_IU_AMSubmissionLevelChecklist]
	
/*
Author		: Shailesh Desai
Created On	: 07/09/2018
Description	: [Beta_usp_IU_AMSubmissionLevelChecklist]
Parameters	: EXEC  [dbo].[Beta_usp_IU_AMSubmissionLevelChecklist]				
*/


@AMSubmissionLevelChecklistID	INT=0
,@SelectionID	INT=0
,@CommunicationwithCandidateaftersubmission	BIT=0
,@DiscussedClient	BIT=0
,@DiscussedJobDetail	BIT=0
,@VerifiedSkills	BIT=0
,@VerifiedEducation	BIT=0
,@VerifiedRate	BIT=0
,@Verifiedpositionstype	BIT=0
,@Availabilityforinterview	BIT=0
,@Availabilitytostart	BIT=0
,@AvailabilityforinterviewNotes	VARCHAR(500)=NULL
,@AvailabilitytostartNotes	VARCHAR(500)=NULL
,@CreatedBy	INT=0
,@CompanyID		TINYINT=0

AS
     BEGIN
         BEGIN TRY
            ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
            SET NOCOUNT ON;
			
			Declare @ID  INT = 0
            --BEGIN TRAN;
		     --==========================================================================         
            IF NOT EXISTS
            (
                 SELECT 1
                 FROM AMSubmissionLevelChecklist WITH (NOLOCK)
                 WHERE SelectionID = @SelectionID
            )
                BEGIN  
                             INSERT INTO [dbo].[AMSubmissionLevelChecklist]
                             (
								SelectionID
								,CommunicationwithCandidateaftersubmission
								,DiscussedClient
								,DiscussedJobDetail
								,VerifiedSkills
								,VerifiedEducation
								,VerifiedRate
								,Verifiedpositionstype
								,Availabilityforinterview
								,Availabilitytostart
								,AvailabilityforinterviewNotes
								,AvailabilitytostartNotes
								,CreatedBy
								,CreateDate
								,CompanyID
								)
                             VALUES
                             (
								@SelectionID
								,@CommunicationwithCandidateaftersubmission
								,@DiscussedClient
								,@DiscussedJobDetail
								,@VerifiedSkills
								,@VerifiedEducation
								,@VerifiedRate
								,@Verifiedpositionstype
								,@Availabilityforinterview
								,@Availabilitytostart
								,@AvailabilityforinterviewNotes
								,@AvailabilitytostartNotes
								,@CreatedBy
								,GETDATE()
								,@CompanyID
                             );
                             SET @ID = IDENT_CURRENT('AMSubmissionLevelChecklist');
                END;
            ELSE
				BEGIN
                    
					UPDATE [dbo].[AMSubmissionLevelChecklist]
						SET
								SelectionID = @SelectionID
								,CommunicationwithCandidateaftersubmission = @CommunicationwithCandidateaftersubmission
								,DiscussedClient = @DiscussedClient
								,DiscussedJobDetail = @DiscussedJobDetail
								,VerifiedSkills = @VerifiedSkills
								,VerifiedEducation = @VerifiedEducation
								,VerifiedRate = @VerifiedRate
								,Verifiedpositionstype = @Verifiedpositionstype
								,Availabilityforinterview = @Availabilityforinterview
								,Availabilitytostart = @Availabilitytostart
								,AvailabilityforinterviewNotes = @AvailabilityforinterviewNotes
								,AvailabilitytostartNotes = @AvailabilitytostartNotes
								,ModifiedBy = @CreatedBy
								,ModifiedDate = GETDATE()
								,CompanyID	= @CompanyID		
					WHERE SelectionID = @SelectionID;
				END
            
		Select @ID;

         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
             --ROLLBACK TRAN;
         END CATCH;
     END;

GO

