CREATE PROCEDURE [Beta_usp_Get_OffBoardChecklist_EmailTemplate] 
--	Author		: Sweta Rana
--	CreatedOn	: 24-7-2019
--	Description	: OffBoardChecklist all details with email template...............				
--	Parameters	: EXEC  [dbo].[Beta_usp_Get_OffBoardChecklist_EmailTemplate] 1,90,1081,1
					
@CompanyID TINYINT = 0
--,@CandidateID INT=0
,@ContractorTerminationRequestID INT = 0
,@UserID INT=0
,@ClientAccountTypeID INT =0


AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		--==============USER INFORMATION ===========================
		DECLARE @FromEmailID INT=0
		DECLARE @Ext VARCHAR(5)=NULL
		DECLARE @CurrentUserEmail VARCHAR(255)=NULL
		DECLARE @CurrentUserName VARCHAR(50)=''
		DECLARE @LoginUserEmail VARCHAR(50)=''
		DECLARE @UserCellNo VARCHAR(20)=NULL
		DECLARE @UserWorkPhone VARCHAR(20)=NULL
		

		--SELECT @Ext=Extension,
		--	@FromEmailID=FM.FromEmailID,
		--	@CurrentUserEmail=FM.Email,
		--	@CurrentUserName=UM.DisplayUserName 
		--	,@LoginUserEmail=um.UserEmail
		--	,@UserCellNo=um.CellPhone
		--FROM UserMaster UM WITH(NOLOCK)
		--INNER JOIN UserCompanyTxn uct WITH(NOLOCK)
		--	ON uct.UserID=um.UserID 
		--INNER JOIN FromEmailMaster FM WITH(NOLOCK)
		--	ON uct.FromEmailID=FM.FromEmailID AND FM.IsActive=1				
		-- WHERE UM.UserID=@UserID 
		--	AND uct.ClientAccountTypeID=@ClientAccountTypeID 
		--	AND uct.CompanyID=@CompanyID

		IF OBJECT_ID('tempdb..#UserTemp') IS NOT NULL
                 BEGIN
                     DROP TABLE #UserTemp;
                 END;

		CREATE TABLE #UserTemp
		(
			
			Extension VARCHAR(5),
			FromEmailID INT,
			CurrentUserEmail VARCHAR(255),
			CurrentUserName VARCHAR(50),
			LoginUserEmail VARCHAR(50),
			UserCellNo VARCHAR(20),
			UserWorkPhone VARCHAR(20),
		)

		

		INSERT INTO #UserTemp EXEC Beta_usp_Get_UserSignatureByUserID @UserID, @CompanyID, @ClientAccountTypeID 

		SELECT 
			@Ext=Extension
			,@FromEmailID=FromEmailID
			,@CurrentUserEmail=CurrentUserEmail
			,@CurrentUserName=CurrentUserName 
			,@LoginUserEmail=LoginUserEmail
			,@UserCellNo=UserCellNo
			,@UserWorkPhone=UserWorkPhone
			FROM #UserTemp



	--==============END OF USER INFO ===========================
		--====variable declare--==============================
		DECLARE @CandidateName VARCHAR(100)
		DECLARE @CandidateID INT
		DECLARE @FirstName VARCHAR(100)
		DECLARE @Template VARCHAR(MAX)=NULL
		DECLARE @URL VARCHAR(MAX)=NULL
		--================Set Varibale ===========================
		SELECT @CandidateName=dbo.fnConvert_TitleCase(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),'')),
		@CandidateID=CM.CandidateID
		FROM ContractorTerminationRequest CR 
						Right JOIN EmploymentOfferAcceptedTXN EOATxn WITH(NOLOCK) ON CR.EmploymentOATXNID=EOATxn.EmploymentOATXNID
						Right JOIN OfferAcceptedTXN  OATxn WITH(NOLOCK) ON EOATxn.OfferAcceptedTXNID=OATxn.OfferAcceptedTXNID
						Right JOIN MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID=OATxn.MultipleSelectionID
						Right JOIN Selection S WITH(NOLOCK) ON S.SelectionID=MS.SelectionID
						Right JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID=S.CandidateID 
		WHERE CR.ContractorTerminationRequestID=@ContractorTerminationRequestID
		AND CR.CompanyID=@CompanyID

		--SITE URL
		DECLARE @SiteUrl VARCHAR(500)=NULL
		DECLARE @ActionName VARCHAR(50)='Acknowledge/OffBoardingChecklist?sp=';
		SELECT @SiteUrl=KeyValue
					FROM AppConfig
					 WHERE CompanyID = @CompanyID
							  AND KeyText = 'SiteURL.CRA';


	--============SET URL ENCODED WITH OFF Board Checklist LINK==========================
	DECLARE @qs VARCHAR(500)=NULL,@encoded VARCHAR(500)=NULL
	SET @qs='id='+ LTRIM(RTRIM(STR(@ContractorTerminationRequestID)))
		SET @qs = @qs + '&cid=' +LTRIM(RTRIM(STR(@CandidateID)))
		--SELECT @encoded=dbo.UrlEncode([dbo].[Encrypt](@qs,'rangam','sarkar', 'SHA1', 2,'OFRna73m*aze01xY',256))		
		--SELECT @encoded=[dbo].[AESEncrypt](@qs)
		SELECT @encoded=dbo.UrlEncode([dbo].[AESEncrypt](@qs))
		SET @URL=@SiteUrl+@ActionName+@encoded
		IF(@ContractorTerminationRequestID > 0)
		--EMAIL TEMPLATE
				BEGIN
						SELECT @Template=ViewContent
						FROM ViewMaster WITH (NOLOCK) 
						WHERE ViewPath='/Views/MailTemplate/OffBoardChecklistForm.cshtml' AND CompanyID=@CompanyID					
				END

		IF @Template IS NOT NULL
		 BEGIN
					
				--SET @URL=@WebUrl+'/HumanResource/OffBoardingChecklist'

			SET @Template=REPLACE(@Template,'#ExtNo#','Ext:'+ ISNULL(@Ext,''))
					SET @Template=REPLACE(@Template,'#UserEmail#',ISNULL(@CurrentUserEmail,''))
					SET @Template=REPLACE(@Template,'#UserName#',ISNULL(@CurrentUserName,''))
					SET @Template=REPLACE(@Template,'#Candidate#',ISNULL(@CandidateName,''))
					--SET @Template=REPLACE(@Template,'#UserWorkPhone#',ISNULL(@UserWorkPhone,''))
					SET @Template=REPLACE(@Template,'#UserDirectPhone#',CASE WHEN @UserWorkPhone IS NOT NULL AND @UserWorkPhone<>'908-704-8843' THEN '<b>Direct Phone :</b>'+@UserWorkPhone ELSE '' END)
					SET @Template=REPLACE(@Template,'#SourceProsOffBoardChecklistURL#',ISNULL(@URL,''))


						SELECT Obtxn.OffBoardingChecklistTxnID,
						CR.ContractorTerminationRequestID,
						CandidateName=@CandidateName,
						CM.CandidateID
						,EmailSubject='Exit Interview : '+ RM.RequirementCode +' : ' + @CandidateName
						,EmailBody=@Template
						,cm.Email  as EmailTo 
						,FromEmailID=@FromEmailID
						,FromEmail=@CurrentUserEmail
						FROM OffBoardingChecklistTxn Obtxn 
						Right join ContractorTerminationRequest CR  ON Obtxn.ContractorTerminationRequestID=CR.ContractorTerminationRequestID
						Right JOIN EmploymentOfferAcceptedTXN EOATxn WITH(NOLOCK) ON CR.EmploymentOATXNID=EOATxn.EmploymentOATXNID
						Right JOIN OfferAcceptedTXN  OATxn WITH(NOLOCK) ON EOATxn.OfferAcceptedTXNID=OATxn.OfferAcceptedTXNID
						Right JOIN MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID=OATxn.MultipleSelectionID
						Right JOIN Selection S WITH(NOLOCK) ON S.SelectionID=MS.SelectionID
						Right JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID=S.CandidateID 
						Right JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID=S.RequirementID
						Right JOIN ClientMaster C WITH(NOLOCK) ON RM.ClientID=C.ClientID
						WHERE CR.ContractorTerminationRequestID=@ContractorTerminationRequestID
						AND CR.CompanyID=@CompanyID
		END

		

		SET NOCOUNT OFF	
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

