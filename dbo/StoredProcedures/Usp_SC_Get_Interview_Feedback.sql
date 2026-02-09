

CREATE PROCEDURE [Usp_SC_Get_Interview_Feedback]
--==============================================
/*
	Author		: Haresh Kyada
	Created On	: 26 JUL 2022
	Description	: Update interview result status completed
	Parameters	: EXEC [dbo].[Usp_SC_Get_Interview_Feedback] 2289,2560,1				
*/
--==============================================
@InterviewID INT=0,
@InterviewDetailID INT=0,
@CompanyID INT=1
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
           SET NOCOUNT ON;
           SELECT 
				IFM.QuestionText,
				iFeed.InterviewFeedbackTxnID
				--,iFeed.InterviewID
				--,iFeed.InterviewRound
				,iFeed.InterviewFeedbackID
				,iFeed.AnswerText
				--,iFeed.UserID
				,iFeed.CreatedDate
				,UM.DisplayUserName
			FROM InterviewFeedbackTxn iFeed WITH(NOLOCK)
			INNER JOIN InterviewFeedbackMaster IFM WITH(NOLOCK)
				ON IFM.InterviewFeedbackID=iFeed.InterviewFeedbackID
			INNER JOIN UserMaster UM WITH(NOLOCK)
				ON UM.UserID=iFeed.UserID
			WHERE iFeed.InterviewID=@InterviewID AND iFeed.InterviewDetailID=@InterviewDetailID
            SET NOCOUNT OFF;
		END TRY
        BEGIN CATCH
            EXEC uspErrorHandling;
            ROLLBACK TRAN;
        END CATCH;
     END;

GO

