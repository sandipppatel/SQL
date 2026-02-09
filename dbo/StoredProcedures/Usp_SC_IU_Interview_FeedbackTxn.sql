
CREATE PROCEDURE [Usp_SC_IU_Interview_FeedbackTxn]

--Author		: Haresh Kyada
--Created On	: 06/06/2022
--Description	: [Usp_SC_IU_Interview_FeedbackTxn]
--Parameters	: EXEC  [dbo].[Usp_SC_IU_Interview_FeedbackTxn]				

@InterviewID INT = 0,
@InterviewDetailID INT = 0,
@InterviewRound INT=0,
@UserID INT = NULL,
@dtTable TT_SC_InterviewFeedbackMasterType  READONLY
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
		IF NOT EXISTS (SELECT 1 FROM UserMaster WITH(NOLOCK) WHERE UserEmail = (SELECT TOP 1 UserEmail from TalentArbor.dbo.UserMaster WITH(NOLOCK) WHERE UserId=@UserID))
			BEGIN
				DECLARE @UserRoleID INT=40 --Employer --check based on production if 
				INSERT INTO UserMaster(UserEmail,Password,RoleID,DisplayuserName,IsActive,IsRemote,IsCallScriptEnabled,LocationID,CompanyID)
				SELECT UserEmail,Password,@UserRoleID,DisplayuserName,IsActive,IsRemote,IsCallScriptEnabled,LocationID,CompanyID
				FROM TalentArbor.dbo.UserMaster WITH(NOLOCK) where UserId=@UserID
				SET @UserID = IDENT_CURRENT('UserMaster'); 
			END
		ELSE
			BEGIN
				SET @UserID = (SELECT TOP 1 UserId FROM UserMaster WITH(NOLOCK)  WHERE UserEmail = (SELECT TOP 1 UserEmail FROM TalentArbor.dbo.UserMaster WITH(NOLOCK)  WHERE UserId=@UserID))
			END	


		IF(@InterviewID>0 AND NOT EXISTS(select 1 from InterviewFeedbackTxn WITH(NOLOCK) WHERE UserID=@UserID AND InterviewDetailID=@InterviewDetailID))
			BEGIN
				INSERT INTO InterviewFeedbackTxn(InterviewID,InterviewRound,InterviewFeedbackID,AnswerText,UserID,CreatedDate,InterviewDetailID)
				SELECT @InterviewID,@InterviewRound,InterviewFeedbackID,AnswerText,@UserID,GETDATE(),@InterviewDetailID 
				FROM @dtTable
				SELECT 1
			END
		ELSE
			BEGIN
				UPDATE InterviewFeedbackTxn 
				SET AnswerText=dt.AnswerText
				FROM InterviewFeedbackTxn IFT 
				inner join @dtTable dt 
					On dt.InterviewFeedbackID=IFT.InterviewFeedbackID
				WHERE IFT.UserID=@UserID 
					AND IFT.InterviewDetailID=@InterviewDetailID
					AND IFT.InterviewID=@InterviewID
			END
		SELECT 2
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;	
	END CATCH;
END;

GO

