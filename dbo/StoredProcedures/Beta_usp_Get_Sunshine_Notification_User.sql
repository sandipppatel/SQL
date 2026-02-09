

CREATE PROCEDURE [Beta_usp_Get_Sunshine_Notification_User] 
/*
Author		: SWETA RANA
Created On	: 11/16/2018
Description	: Selection For SunshineRegistration
Parameters	: EXEC  [dbo].[Beta_usp_Get_Sunshine_Notification_User] 
				@SelectionID=10928206
				,@CandidateID=1240677
				,@CompanyID=1
				,@UserID=2374
				,@SunshineActID=21
*/
@SelectionID INT = 0	
,@CandidateID INT=0
,@CompanyID TINYINT=0	
,@UserID INT=0	
,@SunshineActID INT=0
,@ClientAccountTypeID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		DECLARE 
		@EmailBody VARCHAR(max)='',
		@CandidateName VARCHAR(150)='',
		@ClientName VARCHAR(250)='',
		@RequirementCode VARCHAR(50)='',
		@EmailSubject VARCHAR(200)=NULL,
		@UserEmail varchar(2000)=null,		 
		@ProviderName varchar(200)='',
        @Address varchar(200)='',
        @City varchar(100)='',
        @State varchar(100)='',
        @ZipCode varchar(15) ='',
        @Credential varchar(500)='',
        @PayeeName varchar(200)='',
        @FedralTaxID varchar(20)='',
        @CheckNumber varchar(20)='',
        @PaymentDate datetime='',
        @PaymentAmount numeric(9,2)=0,
        @EventDetails varchar(2000)='',
		@TLMEmail VARCHAR(255)=NULL,
		@AMEmail VARCHAR(255)=NULL
		


		--GET Sunshine Act Details
		SELECT  @CandidateID=ESA.CandidateID
			,@CandidateName=nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),'') 
			,@SelectionID=S.SelectionID
			,@RequirementCode=RM.RequirementCode
			,@ProviderName=ESA.ProviderName
			,@ClientName=client.ClientName
			,@Address=ESA.Address
			,@City=ESA.City
			,@State=ESA.State
			,@ZipCode=ESA.ZipCode
			,@Credential=ESA.Credential
			,@PayeeName=ESA.PayeeName
			,@FedralTaxID=ESA.FedralTaxID
			,@CheckNumber=ESA.CheckNumber
			,@PaymentDate=ESA.PaymentDate
			,@PaymentAmount=ESA.PaymentAmount
			,@EventDetails=ESA.EventDetails
			,@AMEmail=ACname.UserEmail
			,@TLMEmail=TeamLead.UserEmail
			
	 FROM EmploymentSunshineAct ESA  WITH(NOLOCK)
			INNER JOIN EmploymentMaster EM  WITH(NOLOCK)
			ON ESA.CandidateID=EM.CandidateID
			INNER JOIN EmploymentOfferAcceptedTXN EOAT WITH(NOLOCK)
			ON EOAT.EmploymentMasterID=EM.EmploymentMasterID
			INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)
			ON OAT.OfferAcceptedTXNID=EOAT.OfferAcceptedTXNID
			INNER JOIN MultipleSelection MS WITH(NOLOCK)
			ON MS.MultipleSelectionID=OAT.MultipleSelectionID
			INNER JOIN Selection S WITH(NOLOCK)
			ON MS.SelectionID=s.SelectionID
			INNER JOIN vw_CandidateBasicDetail CM WITH(NOLOCK)
			ON  CM.CandidateID=ESA.CandidateID
			INNER JOIN RequirementMaster RM WITH(NOLOCK)
			ON  RM.RequirementID=S.RequirementID
			INNER JOIN ClientMaster client WITH(NOLOCK)
			ON client.ClientID=RM.ClientID
			LEFT OUTER join RequirementUserTxn rut WITH(NOLOCK) on rm.RequirementID=rut.RequirementID
			LEFT OUTER join UserMaster ACname WITH(NOLOCK)ON ACname.UserID=RUT.AccountManager
			LEFT OUTER join UserMaster TeamLead WITH(NOLOCK) ON RUT.TeamLead=TeamLead.UserID
			WHERE 
			ESA.CompanyID=@CompanyID	
			AND S.SelectionID=@SelectionID
			AND ESA.CandidateID=@CandidateID
			AND ESA.SunshineActID=@SunshineActID


			-- GET User Details

	DECLARE @FromEmailID INT=0
		DECLARE @Ext VARCHAR(5)=NULL
		DECLARE @CurrentUserEmail VARCHAR(255)=NULL
		DECLARE @CurrentUserName VARCHAR(50)=''
		DECLARE @LoginUserEmail VARCHAR(50)=''

		SELECT @Ext=Extension,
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

		 --REPLACE Emailbody
		SET @EmailSubject='New Sunshine Act addition'+' '+@CandidateName
			SELECT @EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/SunshineActRegistration.cshtml'
							AND CompanyID=@CompanyID

			IF(@EmailBody IS NOT NULL )
			BEGIN
			DECLARE @EmailText varchar(max)
				SET @EmailText=@EmailBody
				DECLARE @FinaleURL VARCHAR(500)
				DECLARE @EmailTo VARCHAR(1000)=NULL
				SELECT @EmailTo=KeyValue from AppConfig where KeyText='RCI.Common.HR' AND CompanyID=@CompanyID
				SET @EmailText=REPLACE(@EmailText,'#CandidateName#',ISNULL(@CandidateName,''))
				SET @EmailText=REPLACE(@EmailText,'#Supplier#',ISNULL(@ClientName,''))
				SET @EmailText=REPLACE(@EmailText,'#RequirementCode#',ISNULL(@RequirementCode,''))
				SET @EmailText=REPLACE(@EmailText,'#ProvideName#',ISNULL(@ProviderName,''))
				SET @EmailText=REPLACE(@EmailText,'#Address#',ISNULL(@Address,''))
				SET @EmailText=REPLACE(@EmailText,'#Payee#',ISNULL(@PayeeName,''))
				SET @EmailText=REPLACE(@EmailText,'#FeredalTaxID#',ISNULL(@FedralTaxID,''))
				SET @EmailText=REPLACE(@EmailText,'#CheckNumber#',ISNULL(@CheckNumber,''))
				SET @EmailText=REPLACE(@EmailText,'#PayDate#',ISNULL(@PaymentDate,''))
				SET @EmailText=REPLACE(@EmailText,'#PayAmount#',ISNULL(@PaymentAmount,0))
				SET @EmailText=REPLACE(@EmailText,'#EvenTransaction#',ISNULL(@EventDetails,''))
				SET @EmailText=REPLACE(@EmailText,'#Credentials#',ISNULL(@Credential,''))
				SET @EmailText=REPLACE(@EmailText,'#Title#',ISNULL('New Sunshine Act addition by ',''))
				SET @EmailText=REPLACE(@EmailText,'#UserName#',ISNULL(@CurrentUserName,''))
				SET @EmailText=REPLACE(@EmailText,'#ExtNo#',ISNULL(@Ext,''))
				SET @EmailText=REPLACE(@EmailText,'#UserEmail#',ISNULL(@CurrentUserEmail,''))


				
				IF @AMEmail IS NOT NULL OR @AMEmail<>''
					BEGIN
						SET @EmailTo=@EmailTo +';' +@AMEmail 
					END

				IF @TLMEmail IS NOT NULL OR @TLMEmail<>''
					BEGIN
						SET @EmailTo=@EmailTo +';'+@TLMEmail
					END

			END
			
			DECLARE @ID INT=0
			EXEC Beta_usp_IU_EmailNotificationToUser  
								@EmailTo,
								@CurrentUserEmail,
								@CurrentUserEmail,
								@EmailSubject,
								@EmailText,
								@FromEmailID,
								@UserID,
								@CompanyID,								
								@ID OUTPUT	
									
					SELECT @ID;			

	SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

