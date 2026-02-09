

CREATE PROCEDURE [dbo].[Beta_usp_Get_OnBoarding_Hiring_Notification_ToCandidate]
--Author		: Haresh Kyada
--Updated On	: 02/12/2019
--Description	: Hiring email notification to candidate... 
--Parameters	: Exec [Beta_usp_Get_OnBoarding_Hiring_Notification_ToCandidate]  10811882,1081,1
(
@SelectionID INT = NULL
,@UserID INT=0
,@ClientAccountTypeID INT=0
,@CompanyID TINYINT = NULL
)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		DECLARE @SendEmail VARCHAR(255) = NULL
		DECLARE @SendCandidateIDs INT = 0
		DECLARE @RemainingSendEmail VARCHAR(255) = NULL
		DECLARE @RemainingCandidateIDs INT = 0

		DECLARE @FromEmailID INT=0
		DECLARE @Ext VARCHAR(5)=NULL
		DECLARE @CurrentUserEmail VARCHAR(255)=NULL
		DECLARE @CurrentUserName VARCHAR(50)=''
		DECLARE @LoginUserEmail VARCHAR(50)=''
		DECLARE @UserCellNo VARCHAR(20)=NULL
		
		SELECT	@Ext=Extension,
				@FromEmailID=FM.FromEmailID,
				@CurrentUserEmail=FM.Email,
				@CurrentUserName=UM.DisplayUserName 
				,@LoginUserEmail=um.UserEmail
		FROM UserMaster UM WITH(NOLOCK)
		INNER JOIN UserCompanyTxn uct WITH(NOLOCK)
			ON uct.UserID=um.UserID 
		INNER JOIN FromEmailMaster FM WITH(NOLOCK)
			ON uct.FromEmailID=FM.FromEmailID AND FM.IsActive=1				
		 WHERE UM.UserID=@UserID 
			AND uct.ClientAccountTypeID=@ClientAccountTypeID
			AND UCT.CompanyID=@CompanyID

		--CHECK IF EMAIL IS ALREADY SENT OR NOT 
		SELECT @SendEmail = cm.Email
			,@SendCandidateIDs = CM.CandidateID
		FROM CandidateMaster CM WITH (NOLOCK)
		INNER JOIN EmailToCandidateTxn ETXN WITH (NOLOCK) ON ETXN.CandidateID = CM.CandidateID
		INNER JOIN EmailToCandidate ETC WITH (NOLOCK) ON ETC.EmailToCandidateID = ETXN.EmailToCandidateID
		INNER JOIN Selection S WITH(NOLOCK) ON s.CandidateID=cm.CandidateID AND s.RequirementID=ETC.RequirementID
		WHERE S.CompanyID=@CompanyID
			AND S.SelectionID=@SelectionID
			AND ETC.EmailSentTypeID = 7
		IF(@SendEmail IS NULL)
		BEGIN
			SELECT @RemainingSendEmail = cm.Email
				,@RemainingCandidateIDs = CM.CandidateID
			FROM CandidateMaster CM WITH (NOLOCK)
			INNER JOIN Selection S WITH(NOLOCK) ON s.CandidateID=cm.CandidateID 
			WHERE S.SelectionID = @SelectionID
		END
		
		SELECT 
			EmailBody =che.HiringEmailText
            ,EmailSubject = 'Employment Contract - Rangam Consultants Inc.'
            ,EmailFrom = @CurrentUserEmail
            ,FromEmailID = @FromEmailID
            ,EmailSentTypeID = 7 -- contract type email to candidate
			,EmailTo=@RemainingSendEmail
            ,RemainingSendEmail=@RemainingSendEmail
			,RemainingCandidateIDs=@RemainingCandidateIDs
			,SendCandidateEmail=@SendEmail
			,SendCandidateIDs=@SendCandidateIDs 
			,s.CandidateID
			,RM.ClientID
			,RM.RequirementID
			,RM.RequirementCode
			,RM.ClientID
			,BCCTo=NULL
			,CCTo=NULL
			
		FROM RequirementMaster rm WITH (NOLOCK)
			INNER JOIN ClientMAster CmM WITH (NOLOCK) ON CmM.ClientID = RM.ClientID
			LEFT OUTER JOIN ClientHiringEmail che WITH (NOLOCK) ON che.ClientID = CmM.ClientID		
			INNER JOIN Selection S WITH(NOLOCK) ON S.RequirementID=rm.RequirementID
		WHERE S.SelectionID = @SelectionID AND S.CompanyID=@CompanyID
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

