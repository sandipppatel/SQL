
CREATE PROCEDURE [dbo].[Beta_usp_Get_TerminationContractLetter_Notification_ToCandidate]
--Author		: Haresh Kyada
--Updated On	: 02/25/2019
--Description	: Contract Termination Letter.. 
--Parameters	: Exec [Beta_usp_Get_TerminationContractLetter_Notification_ToCandidate]  3244911,1081,1,1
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
		DECLARE @EmploymentProjectStatusMasterID INT=0,@EmploymentOATXNID INT=0

		
		SELECT @EmploymentProjectStatusMasterID=EPSD.EmploymentProjectStatusMasterID,@EmploymentOATXNID=eoTXN.EmploymentOATXNID			
		,@ClientAccountTypeID=client.ClientAccountTypeID
		FROM Selection S WITH(NOLOCK)
			inner join RequirementMaster RM WITH(NOLOCK)
				on RM.requirementID=S.RequirementID
			inner join ClientMaster client with(nolock)
				on client.ClientID=rm.ClientID
			INNER JOIN MultipleSelection MS WITH(NOLOCK)
				ON MS.SelectionID=S.SelectionID AND MS.ActionTaken=7
			INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK)
				ON oTxn.MultipleSelectionID=MS.MultipleSelectionID
			INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK)
				ON OAM.OfferAcceptedID=oTxn.OfferAcceptedID
			LEFT JOIN EmploymentOfferAcceptedTXN eoTXN WITH(NOLOCK)
				ON eoTXN.OfferAcceptedTXNID=oTxn.OfferAcceptedTXNID
			LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK)
				ON EPSD.EmploymentOATXNID=eoTXN.EmploymentOATXNID			
			WHERE S.SelectionID= @SelectionID AND S.CompanyID=@CompanyID

		DECLARE @EmailBody NVARCHAR(max)=NULL
		DECLARE @Subject VARCHAR(500)=NULL

		DECLARE @Emailcc VARCHAR(500)=NULL
		SELECT @Emailcc=keyValue FROM AppConfig (NOLOCK) WHERE KeyText='RCI.Common.HR'
		AND CompanyID=@CompanyID

		DECLARE @EmailSubject VARCHAR(500) = NULL
		DECLARE @SendEmail VARCHAR(255) = NULL
		DECLARE @SendCandidateIDs INT = 0
		DECLARE @RemainingSendEmail VARCHAR(255) = NULL
		DECLARE @RemainingCandidateIDs INT = 0

		DECLARE @ClientName VARCHAR(255) = NULL
		DECLARE @EndDate VARCHAR(20);		
		DECLARE @CandidateName VARCHAR(255) = NULL
		

		DECLARE @FromEmailID INT=0
		DECLARE @Ext VARCHAR(5)=NULL
		DECLARE @CurrentUserEmail VARCHAR(255)=NULL
		DECLARE @CurrentUserName VARCHAR(50)=''
		DECLARE @LoginUserEmail VARCHAR(50)=''
		DECLARE @UserCellNo VARCHAR(20)=NULL
		DECLARE @UserWorkPhone VARCHAR(20)=NULL
		
		SELECT @Ext=Extension
			,@FromEmailID=ISNULL(FM.FromEmailID,frm.FromEmailID)
			,@CurrentUserEmail=ISNULL(FM.Email,frm.Email)
			,@CurrentUserName=UM.DisplayUserName 
			,@LoginUserEmail=um.UserEmail
			,@UserCellNo=um.CellPhone
			,@UserWorkPhone=um.WorkPhone	
		FROM UserMaster UM WITH(NOLOCK)
		LEFT JOIN UserCompanyTxn uct WITH(NOLOCK)
			ON uct.UserID=um.UserID 
		LEFT JOIN FromEmailMaster FM WITH(NOLOCK)
			ON uct.FromEmailID=FM.FromEmailID AND fm.IsActive=1
		LEFT JOIN (SELECT FromEmailID,Email,UserName,[Password]
		FROM FromEmailMaster 
			WHERE FromEmailID in(1,17) AND  CompanyID=@CompanyID
		) frm on frm.FromEmailID=CASE WHEN @ClientAccountTypeID=2 THEN 17 ELSE 1 END and uct.FromEmailID is null
		
		 WHERE UM.UserID=@UserID AND uct.CompanyID=@CompanyID
		 and uct.ClientAccountTypeID=@ClientAccountTypeID

		--CHECK IF EMAIL IS ALREADY SENT OR NOT 
		--Get Email Body text
		IF @ClientAccountTypeID=1
			BEGIN
				IF(@EmploymentProjectStatusMasterID=3)
					BEGIN
						SET @Subject='Project completed letter'
						SELECT @EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/ProjectCompleteLetter.cshtml'
						AND CompanyID=@CompanyID					
					END
				ELSE IF(@EmploymentProjectStatusMasterID=8)
					BEGIN
						SET @Subject='contract terminated letter'
						SELECT @EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/TerminationLetterToCandidate.cshtml'
						AND CompanyID=@CompanyID 
					END
		
		SELECT  @RemainingSendEmail = CM.Email
				,@RemainingCandidateIDs = s.CandidateID
				,@CandidateName=ISNULL(Cm.FirstName,cm.LastName)
				,@ClientName=Client.ClientName					
				,@EndDate=CONVERT(VARCHAR(15),enddate.EEDate,101)
					
		FROM Selection S WITH(NOLOCK)
			INNER JOIN CandidateMaster CM WITH(NOLOCK) 
				ON CM.CandidateID=S.CandidateID
			INNER JOIN RequirementMaster RM WITH(NOLOCK) 
				ON RM.RequirementID=S.RequirementID
			INNER JOIN ClientMaster Client WITH(NOLOCK) 
				ON Client.ClientID=RM.ClientID

			INNER JOIN MultipleSelection MS WITH(NOLOCK)
				ON MS.SelectionID=S.SelectionID AND MS.ActionTaken=7
			INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK)
				ON oTxn.MultipleSelectionID=MS.MultipleSelectionID
						
			LEFT JOIN EmploymentOfferAcceptedTXN eoTXN WITH(NOLOCK)
				ON eoTXN.OfferAcceptedTXNID=oTxn.OfferAcceptedTXNID
			LEFT OUTER JOIN (
				SELECT EmploymentOATXNID , EmploymentExpectedEndDate AS EEDate
				FROM EmploymentEnd ED WITH(NOLOCK) 
				WHERE ModifiedDate = (SELECT Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
						WHERE ED.EmploymentOATXNID = ED1.EmploymentOATXNID 
						GROUP BY ED1.EmploymentOATXNID)
				) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID 
			WHERE S.SelectionID=@SelectionID AND S.CompanyID=@CompanyID
		
		
			SET @EmailSubject= @Subject
			SET @EmailBody=REPLACE(@EmailBody,'#CandidateName#',ISNULL(@CandidateName,''))
			SET @EmailBody=REPLACE(@EmailBody,'#EndDate#',ISNULL(@EndDate,''))
			SET @EmailBody=REPLACE(@EmailBody,'#ClientName#',ISNULL(@ClientName,''))
			
			SET @EmailBody=REPLACE(@EmailBody,'#ExtNo#','Ext:'+ ISNULL(@Ext,''))
			SET @EmailBody=REPLACE(@EmailBody,'#UserEmail#',ISNULL(@CurrentUserEmail,''))
			SET @EmailBody=REPLACE(@EmailBody,'#UserName#',ISNULL(@CurrentUserName,''))
			--SET @EmailBody=REPLACE(@EmailBody,'#UserWorkPhone#',ISNULL(@UserWorkPhone,''))
			SET @EmailBody=REPLACE(@EmailBody,'#UserDirectPhone#',CASE WHEN @UserWorkPhone IS NOT NULL AND  @UserWorkPhone<>'908-704-8843' THEN '<b>Direct Phone :</b>'+@UserWorkPhone ELSE '' END)
				
		SELECT 
			EmailBody =@EmailBody
            ,EmailSubject = @EmailSubject
            ,FromEmail = @CurrentUserEmail
            ,FromEmailID = @FromEmailID
            ,EmailSentTypeID = 1 -- contract type email to candidate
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
			,CCTo=ISNULL(@Emailcc,'')--+';'+ISNULL(TL.TeamLeadEmail,'')
			
		FROM RequirementMaster rm WITH (NOLOCK)
		INNER JOIN Selection S WITH(NOLOCK) ON S.RequirementID=rm.RequirementID
		INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID=rm.ClientID
		INNER JOIN RequirementUserTxn RUT WITH(NOLOCK)
			ON RUT.RequirementID=RM.RequirementID
		LEFT JOIN (SELECT RCUM.UserID,rcuctxn.ClientAccountTypeID
				, rcfm.Email as 'TeamLeadEmail'
			FROM UserMaster RCUM WITH(NOLOCK) 
			LEFT OUTER JOIN UserCompanyTxn rcuctxn WITH(NOLOCK) 
				ON rcuctxn.UserID=RCUM.UserID 	
			LEFT OUTER JOIN FromEmailMaster rcfm WITH(NOLOCK) 
				ON rcfm.FromEmailID=rcuctxn.FromEmailID						
			WHERE RCUM.IsActive=1 AND rcuctxn.CompanyID=@CompanyID
		) AS TL ON TL.UserID=RUT.TeamLead AND  TL.ClientAccountTypeID=CM.ClientAccountTypeID		
			WHERE S.SelectionID = @SelectionID AND S.CompanyID=@CompanyID

		SELECT 0 as EmailToCandidateAttachmentID,@CandidateName as AttachmentName

		END
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

