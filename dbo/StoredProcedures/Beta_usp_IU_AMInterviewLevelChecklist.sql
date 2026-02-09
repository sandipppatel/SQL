CREATE PROCEDURE [Beta_usp_IU_AMInterviewLevelChecklist]
	
/*
Author		: Shailesh Desai
Created On	: 07/09/2018
Description	: [Beta_usp_IU_AMInterviewLevelChecklist]
Parameters	: EXEC  [dbo].[Beta_usp_IU_AMInterviewLevelChecklist]				
*/

@AMInterviewLevelChecklistID	INT=0
,@SelectionID	INT=0
,@Interviewconfirmed	BIT=0
,@InterviewAcceptedinclientPortal	BIT=0
,@Interviewpreparations	BIT=0
,@Callpriortointerview	BIT=0
,@DiscussedClient	BIT=0
,@InterviewDiscussedJobDetail	BIT=0
,@InterviewVerifiedSkills	BIT=0
,@InterviewVerifiedEducation	BIT=0
,@InterviewVerifiedRate	BIT=0
,@InterviewVerifiedpositionstype	BIT=0
,@Callafterinterview	BIT=0
,@CallafterinterviewNotes	VARCHAR(500)=NULL
,@ISWhatExpectNext INT = 0
,@ISConcierge INT = 0
,@CreatedBy	INT=0
,@CompanyID	TINYINT = 0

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
                 FROM AMInterviewLevelChecklist WITH (NOLOCK)
                 WHERE SelectionID = @SelectionID
            )
                BEGIN  
                             INSERT INTO [dbo].[AMInterviewLevelChecklist]
                             (
								SelectionID
								,Interviewconfirmed
								,InterviewAcceptedinclientPortal
								,Interviewpreparations
								,Callpriortointerview
								,DiscussedClient
								,InterviewDiscussedJobDetail
								,InterviewVerifiedSkills
								,InterviewVerifiedEducation
								,InterviewVerifiedRate
								,InterviewVerifiedpositionstype
								,Callafterinterview
								,CallafterinterviewNotes
								,ISWhatExpectNext
								,ISConcierge
								,CreatedBy
								,CreateDate
								,CompanyID
								)
                             VALUES
                             (
								@SelectionID
								,@Interviewconfirmed
								,@InterviewAcceptedinclientPortal
								,@Interviewpreparations
								,@Callpriortointerview
								,@DiscussedClient
								,@InterviewDiscussedJobDetail
								,@InterviewVerifiedSkills
								,@InterviewVerifiedEducation
								,@InterviewVerifiedRate
								,@InterviewVerifiedpositionstype
								,@Callafterinterview
								,@CallafterinterviewNotes
								,@ISWhatExpectNext
								,@ISConcierge
								,@CreatedBy
								,GETDATE()
								,@CompanyID
                             );
                             SET @ID = IDENT_CURRENT('AMInterviewLevelChecklist');
                END;
            ELSE
				BEGIN
                    
					UPDATE [dbo].[AMInterviewLevelChecklist]
						SET
								SelectionID = @SelectionID
								,Interviewconfirmed = @Interviewconfirmed
								,InterviewAcceptedinclientPortal = @InterviewAcceptedinclientPortal
								,Interviewpreparations = @Interviewpreparations
								,Callpriortointerview = @Callpriortointerview
								,DiscussedClient = @DiscussedClient
								,InterviewDiscussedJobDetail = @InterviewDiscussedJobDetail
								,InterviewVerifiedSkills = @InterviewVerifiedSkills
								,InterviewVerifiedEducation = @InterviewVerifiedEducation
								,InterviewVerifiedRate = @InterviewVerifiedRate
								,InterviewVerifiedpositionstype = @InterviewVerifiedpositionstype
								,Callafterinterview = @Callafterinterview
								,CallafterinterviewNotes = @CallafterinterviewNotes
								,ISWhatExpectNext = @ISWhatExpectNext
								,ISConcierge = @ISConcierge								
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

