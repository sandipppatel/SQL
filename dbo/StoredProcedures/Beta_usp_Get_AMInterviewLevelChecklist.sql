CREATE PROCEDURE [Beta_usp_Get_AMInterviewLevelChecklist] 
/*
Author		: Shailesh Desai
Created On	: 07/09/2018
Description	: [Beta_usp_Get_AMInterviewLevelChecklist]
Parameters	: EXEC  [dbo].[Beta_usp_Get_AMInterviewLevelChecklist]				
*/

@CompanyID   TINYINT = 0,
@SelectionID INT     = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;		

		SELECT	
			AMInterviewLevelChecklistID
				,SelectionID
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
				,CompanyID
		FROM AMInterviewLevelChecklist SC
		WHERE SC.SelectionID = @SelectionID;
             
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

