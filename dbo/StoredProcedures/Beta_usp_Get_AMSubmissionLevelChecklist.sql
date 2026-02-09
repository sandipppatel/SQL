CREATE PROCEDURE [Beta_usp_Get_AMSubmissionLevelChecklist] 
/*
Author		: Shailesh Desai
Created On	: 07/09/2018
Description	: [Beta_usp_Get_AMSubmissionLevelChecklist]
Parameters	: EXEC  [dbo].[Beta_usp_Get_AMSubmissionLevelChecklist]				
*/

@CompanyID   TINYINT = 0,
@SelectionID INT     = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;		

		SELECT AMSubmissionLevelChecklistID
				,SelectionID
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
				,CompanyID
		FROM 
		AMSubmissionLevelChecklist SC
		WHERE SC.SelectionID = @SelectionID;            

             
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

