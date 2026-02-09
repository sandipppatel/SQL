


CREATE PROCEDURE [Beta_usp_Get_Sunshine_Notification] 
/*
Author		: SWETA RANA
Created On	: 11/16/2018
Description	: Selection For SunshineRegistration
Parameters	: EXEC  [dbo].[Beta_usp_Get_Sunshine_Notification_ToCandidate] 
				@SelectionID=10943038
				,@CandidateID=0
				,@CompanyID=1
*/
@SelectionID INT = 0	
,@CandidateID INT=0
,@CompanyID TINYINT=0		
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		DECLARE @EmailBody VARCHAR(max)='',
		 @CandidateName VARCHAR(150)='',
		 @ClientName VARCHAR(250)='',
		 @RequirementCode VARCHAR(50)='',
		 @EmailSubject VARCHAR(200)=NULL,
		 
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
           @PaymentAmount numeric(9,2)='',
           @EventDetails varchar(2000)=''
           
         
		SELECT  @CandidateID=ESA.CandidateID
			,@CandidateName=nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),'') 
			,@SelectionID=S.SelectionID
			,@RequirementCode=RM.RequirementCode
			,@ProviderName=ESA.ProviderName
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
			WHERE 
			ESA.CompanyID=@CompanyID	
			AND S.SelectionID=@SelectionID
			AND ESA.CandidateID=@CandidateID



		SET @EmailSubject='New Sunshine Act addition'+''+@CandidateName
			SELECT @EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/SunshineActRegistration.cshtml'
							AND CompanyID=@CompanyID
			IF(@EmailBody IS NOT NULL )
			BEGIN
			declare @EmailText varchar(max)
				set @EmailText=@EmailBody
				DECLARE @FinaleURL VARCHAR(500)

				SET @EmailText=REPLACE(@EmailText,'#CandidateName#',ISNULL(@CandidateName,''))
				SET @EmailText=REPLACE(@EmailText,'#Supplier#',ISNULL(@ClientName,''))
				SET @EmailText=REPLACE(@EmailText,'#RequirementCode#',ISNULL(@RequirementCode,''))
				SET @EmailText=REPLACE(@EmailText,'#ProvideName#',ISNULL(@ProviderName,''))
				SET @EmailText=REPLACE(@EmailText,'#Address#',ISNULL(@Address,''))
				SET @EmailText=REPLACE(@EmailText,'#Payee#',ISNULL(@PayeeName,''))
				SET @EmailText=REPLACE(@EmailText,'#FeredalTaxID#',ISNULL(@FedralTaxID,''))
				SET @EmailText=REPLACE(@EmailText,'#CheckNumber#',ISNULL(@CheckNumber,''))
				SET @EmailText=REPLACE(@EmailText,'#PayDate#',ISNULL(@PaymentDate,''))
				SET @EmailText=REPLACE(@EmailText,'#PayAmount#',ISNULL(@PaymentAmount,''))
				SET @EmailText=REPLACE(@EmailText,'#EvenTransaction#',ISNULL(@EventDetails,''))
				SET @EmailText=REPLACE(@EmailText,'#Credentials#',ISNULL(@Credential,''))
			END

	SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

