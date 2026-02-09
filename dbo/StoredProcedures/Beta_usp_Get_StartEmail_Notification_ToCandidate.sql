
CREATE PROCEDURE [Beta_usp_Get_StartEmail_Notification_ToCandidate]
--Author		: Haresh Kyada
--Updated On	: 04/16/2021
--Description	: Start email to candidate
--Parameters	: Exec [Beta_usp_Get_StartEmail_Notification_ToCandidate]  3244911,1081,1,1
(
@SelectionID INT = NULL
,@UserID INT=0
,@ClientAccountTypeID INT=0
,@CompanyID TINYINT = NULL
,@TemplateID INT=0
)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		DECLARE @EmploymentProjectStatusMasterID INT=0,@EmploymentOATXNID INT=0
		DECLARE @CandidateName Varchar(150)
		DECLARE @CandidateFull Varchar(150)
		DECLARE @ClientName Varchar(150)
		DECLARE @ClientContact Varchar(150)
		DECLARE @StartDate Varchar(100)
		DECLARE @JobLocation Varchar(250)
		DECLARE @SendEmail VARCHAR(255) = NULL
		DECLARE @ClientContactName VARCHAR(255) = NULL
		DECLARE @EmailBody VARCHAR(max)=NULL
		DECLARE @Subject VARCHAR(500)=NULL
		DECLARE @ClientID int=0

		SELECT 
			@EmploymentProjectStatusMasterID=EPSD.EmploymentProjectStatusMasterID
			,@EmploymentOATXNID=eoTXN.EmploymentOATXNID			
			,@ClientAccountTypeID=client.ClientAccountTypeID
			,@CandidateName=CM.FirstName
			,@CandidateFull=NULLIF(CONCAT(CM.FirstName, ' ', NULLIF(CONCAT(CM.LastName, ' '), ' ')), '')
			,@ClientName=client.ClientName
			,@StartDate= REPLACE(OfferAcceptedStartDate, 'MONTH',DATENAME(MM, OfferAcceptedStartDate))
			,@JobLocation=ISNULL(AM.FullAddress,'')
			,@SendEmail=CM.Email
			,@ClientContactName=isnull(contact.ClientContactName,'')
			,@ClientID=RM.ClientID
		FROM Selection S WITH(NOLOCK)
			inner join CandidateMaster CM WITH(NOLOCK)
				ON CM.CandidateID=S.CandidateID
			inner join RequirementMaster RM WITH(NOLOCK)
				on RM.requirementID=S.RequirementID
			inner join ClientMaster client with(nolock)
				on client.ClientID=rm.ClientID
			LEFT OUTER JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = rm.RequirementID
			LEFT OUTER JOIN Beta_vw_AddressDetail am WITH (NOLOCK) ON rl.AddressID = am.AddressID
			LEFT OUTER JOIN RequirementVMSManager VMS WITH (NOLOCK) ON VMS.RequirementID = rm.RequirementID
			LEFT OUTER JOIN ClientContactTxn contact WITH (NOLOCK) ON contact.ClientContactTxnID = VMS.ClientContactTxnID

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
		FROM FromEmailMaster  WITH(NOLOCK)
			WHERE FromEmailID in(1,17) AND  CompanyID=@CompanyID
		) frm on frm.FromEmailID=CASE WHEN @ClientAccountTypeID=2 THEN 17 ELSE 1 END and uct.FromEmailID is null
		
		 WHERE UM.UserID=@UserID AND uct.CompanyID=@CompanyID
		 and uct.ClientAccountTypeID=@ClientAccountTypeID

		--CHECK IF EMAIL IS ALREADY SENT OR NOT 
		--Get Email Body text
		DECLARE @ClientTemplateID INT=0
		IF(@TemplateID=0)
			BEGIN
				SELECT @ClientTemplateID =ClientInterviewTemplateID 
				FROM ClientInterviewTemplate WITH(NOLOCK) WHERE ClientID=@ClientID AND CompanyID=@CompanyID AND IsDefault=1 AND TemplateType=2 -- for Offer Start
			END
		ELSE
			BEGIN
				SET @ClientTemplateID =@TemplateID
			END



		IF @ClientAccountTypeID=1
			BEGIN				
				SET @Subject='Reporting Details and Time Off policy ' 
				SELECT @Subject=Concat(ViewName,' ',@CandidateFull,'@', @ClientName)
					,@EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/StartEmail.cshtml'
				AND CompanyID=@CompanyID									
			END			
			IF(@ClientTemplateID >0)
				BEGIN
					SELECT @EmailBody=InterviewTemplateText FROM ClientInterviewTemplate WITH(NOLOCK) WHERE ClientInterviewTemplateID=@ClientTemplateID 
				END


			
			SET @EmailBody=REPLACE(@EmailBody,'#CandidateName#',ISNULL(@CandidateName,''))
			SET @EmailBody=REPLACE(@EmailBody,'#EmpStartDate#',ISNULL(@StartDate,''))
			SET @EmailBody=REPLACE(@EmailBody,'#ClientName#',ISNULL(@ClientName,''))
			SET @EmailBody=REPLACE(@EmailBody,'#JobLocation#',ISNULL(@JobLocation,''))
			SET @EmailBody=REPLACE(@EmailBody,'#ClientContact#',ISNULL(@ClientContactName,''))
			SET @EmailBody=REPLACE(@EmailBody,'#ExtNo#','Ext:'+ ISNULL(@Ext,''))
			SET @EmailBody=REPLACE(@EmailBody,'#UserEmail#',ISNULL(@CurrentUserEmail,''))
			SET @EmailBody=REPLACE(@EmailBody,'#UserName#',ISNULL(@CurrentUserName,''))
			--SET @EmailBody=REPLACE(@EmailBody,'#UserWorkPhone#',ISNULL(@UserWorkPhone,''))
			SET @EmailBody=REPLACE(@EmailBody,'#UserDirectPhone#',CASE WHEN @UserWorkPhone IS NOT NULL AND  @UserWorkPhone<>'908-704-8843' THEN '<b>Direct Phone :</b>'+@UserWorkPhone ELSE '' END)
				
		SELECT 
			EmailBody =@EmailBody
            ,EmailSubject = @Subject
            ,FromEmail = @CurrentUserEmail
            ,FromEmailID = @FromEmailID
            ,EmailSentTypeID = 1 -- contract type email to candidate
			,EmailTo=@SendEmail            			
			,s.CandidateID
			,RM.ClientID
			,RM.RequirementID
			,RM.RequirementCode
			,RM.ClientID
			,BCCTo=NULL
			,S.SelectionID
		FROM RequirementMaster rm WITH (NOLOCK)
		INNER JOIN Selection S WITH(NOLOCK) ON S.RequirementID=rm.RequirementID
		INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID=rm.ClientID
		INNER JOIN RequirementUserTxn RUT WITH(NOLOCK)
			ON RUT.RequirementID=RM.RequirementID
		WHERE S.SelectionID = @SelectionID AND S.CompanyID=@CompanyID

		
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

