CREATE PROCEDURE [dbo].[Beta_usp_Insert_OffBoardingRequest_Notification_ToUser]       
/*      
Author  : SHAILESH DESAI      
Created On : 29/JAN/2019      
Description : Selection for employment Off Boarding Request Notification Details...............      
Parameters : EXEC  [dbo].[Beta_usp_Insert_OffBoardingRequest_Notification_ToUser] 5413740,1081,1              
*/      
/*          
----------------------------------------------------------------------------------------------------          
Update History :-          
----------------------------------------------------------------------------------------------------          
SrNo.     UpdatedDate      UpdatedBy           Description          
1.        11 July 2024     Srishti Gaur        Adding Start Date , Bill Rate , Pay Rate  CABID:10616      
2.        Oct 23rd 2024    Drashti Patel       CAB ID: 10902 for Client, candidate, termination comment  
3.		  24 June 2025	   Vaibhavi Raval	   Added ; for emailTo field
4.        Jan 16th 2026	   Drashti Patel      to correct @OfferAcceptedID static value issue
*/        
      
@EmploymentOATXNID INT = 0      
,@ContractorTerminationRequestID INT=0      
,@UserID INT=0      
,@CompanyID TINYINT=0       
,@Subject VARCHAR(150)=NULL       
AS      
BEGIN      
 BEGIN TRY      
  SET NOCOUNT ON      
      
  DECLARE @EmailBody VARCHAR(max)=NULL      
      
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
  inner join userCompanyTxn uTxn WITH(NOLOCK)      
   ON utxn.UserID=UM.UserID AND UTxn.ClientAccountTypeID=1      
  INNER JOIN FromEmailMaster FM WITH(NOLOCK)      
   ON FM.FromEmailID=uTxn.FromEmailID AND FM.IsActive=1      
   AND FM.ClientAccountTypeID = 1        
   WHERE UM.UserID=@UserID AND UM.CompanyID=@CompanyID      
      
  SELECT @EmailBody = ViewContent      
             FROM ViewMaster WITH (NOLOCK)      
             WHERE ViewPath = '/Views/MailTemplate/ContractTerminationRequest.cshtml'      
             AND CompanyID = @CompanyID;      
      
      
  -- Requirement and Candidate Details       
   DECLARE @ClientID INT=0      
   DECLARE @ContractorName VARCHAR(150)= NULL;                 
   DECLARE @RequirementClient VARCHAR(250)= NULL;                             
   DECLARE @EmailTo VARCHAR(1000)= NULL;      
   DECLARE @EmailCC VARCHAR(1000)= NULL;      
   DECLARE @SystemAdminEmail VARCHAR(255)='';      
   DECLARE @WorkOrder VARCHAR(150)= NULL;      
   DECLARE @OriginalAssignmentEndDate DATETIME=NULL      
   DECLARE @ActualAssignmentEndDate DATETIME=NULL      
   DECLARE @ReasonforTermination VARCHAR(1000)= NULL;      
   DECLARE @IsCandidateNotified VARCHAR(25)= NULL;      
   DECLARE @NotifyDate DATETIME=NULL      
   DECLARE @IsItemsReturned VARCHAR(25)= NULL;      
   DECLARE @Notes VARCHAR(MAX)= NULL;      
   DECLARE @StartDate DATETIME=NULL;  --CABID:10616    
   DECLARE @BillRate NVARCHAR(50); --CABID:10616    
   DECLARE @PayRate NVARCHAR(50); --CABID:10616    
   DECLARE @RequirementCode VARCHAR(150)= null; --CAB:10902  
   DECLARE @ReasonForTerminationText VARCHAR(500)=null; --CAB:10902  
   DECLARE @OfferAcceptedID INT = 0; 
      
         
   DECLARE @IsLaptop VARCHAR(10)      
   DECLARE @IsLaptopCharger VARCHAR(10)      
   DECLARE @IsCellPhone VARCHAR(10)      
   DECLARE @Items VARCHAR(250)      
      
	     
    SELECT @WorkOrder = CTR.WorkOrder,      
     @OriginalAssignmentEndDate = CTR.OriginalAssignmentEndDate,      
     @ActualAssignmentEndDate = CTR.ActualAssignmentEndDate,      
     @ReasonforTermination = CTR.ReasonforTermination,      
     @IsCandidateNotified = CASE WHEN CTR.IsCandidateNotified = 1 THEN 'YES' ELSE 'NO' END,      
     @NotifyDate = CTR.NotifyDate,      
     @IsItemsReturned = CASE WHEN CTR.IsItemsReturned = 1 THEN 'YES' ELSE 'NO' END,      
     @Notes = CTR.Notes,    
  @StartDate = OAM.OfferAcceptedStartDate,   --CABID:10616    
  @BillRate = CONCAT(crm.CurrencySymbol, '', CAST(OAM.BillRateFromClient AS NVARCHAR(50))),  --CABID:10616    
  @PayRate = CONCAT(crm.CurrencySymbol, '', CAST(OAM.PayRateToCandidate AS NVARCHAR(50))),  --CABID:10616    
     @RequirementCode = RM.RequirementCode, --CABID:10902  
  @ReasonForTerminationText = RTM.ReasonForTerminationText,--CABID:10902  
  @OfferAcceptedID = oTxn.OfferAcceptedID 
     FROM ContractorTerminationRequest CTR WITH(NOLOCK)       
    INNER JOIN EmploymentOfferAcceptedTXN eOtxn WITH(NOLOCK)      
     ON eOtxn.EmploymentOATXNID=CTR.EmploymentOATXNID      
    INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)      
     ON oTxn.OfferAcceptedTXNID=eOtxn.OfferAcceptedTXNID      
    INNER JOIN MultipleSelection MS WITH(NOLOCK)       
     ON MS.MultipleSelectionID=Otxn.MultipleSelectionID      
    INNER JOIN Selection S WITH(NOLOCK)      
     ON S.SelectionID=MS.SelectionID      
    LEFT JOIN CandidateBelongItems CBI WITH(NOLOCK)      
     ON CBI.CandidateID=S.CandidateID AND CBI.OfferAcceptedID=oTxn.OfferAcceptedID     
    LEFT JOIN OfferAcceptedMaster OAM WITH(NOLOCK)    
     ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID    
    LEFT JOIN RequirementMaster RM WITH(NOLOCK)  
     ON  RM.RequirementID=S.RequirementID    
 LEFT JOIN CurrencyMaster crm WITH(NOLOCK)  
  ON crm.CountryID = rm.CountryID        
 LEFT JOIN ReasonForTerminationMaster RTM WITH (NOLOCK)  
  ON RTM.ReasonForTerminationID = CTR.ReasonForTerminationID--CABID:10902  
    WHERE CTR.ContractorTerminationRequestID=@ContractorTerminationRequestID AND CTR.CompanyID=@CompanyID      
      
    SELECT @EmailTo = KeyValue From AppConfig WHERE KeyText = 'RangamCares.ContractTermination.EmailTo' AND CompanyID = @CompanyID      
    SELECT @EmailCC = KeyValue From AppConfig WHERE KeyText = 'RangamCares.ContractTermination.EmailCC' AND CompanyID = @CompanyID      
    SELECT @SystemAdminEmail = KeyValue From AppConfig WHERE KeyText = 'Rangam.SystemAdmin.Email' AND CompanyID = @CompanyID      
      
      
   DECLARE @tableHTML nvarchar(max)=''      
   DECLARE @Table NVARCHAR(MAX) = ''      
   select KeyText=CASE WHEN KeyText='IsLaptop' THEN 'Laptop'       
    WHEN KeyText='IsLaptopCharger' THEN 'Laptop Charger'       
    WHEN KeyText='IsCellPhone' THEN 'Cell Phone'       
    ELSE      
     KeyText      
    END      
   ,KeyValue= CASE WHEN KeyValue='True' THEN 'Yes'       
    WHEN KeyValue='false' THEN 'No'      
    ELSE 'N/A'        
   END      
   into #FinalRecordList from CandidateBelongItemTxn where OfferAcceptedID=@OfferAcceptedID--3171      
      
  --select * from #FinalRecordList      
   IF (SELECT COUNT(0) FROM #FinalRecordList)>0      
    BEGIN      
     SELECT @Table = @Table +'<tr bgcolor="#f1f1f1">' +      
           
      '<td style="color: #000; font-weight: bold; font-size: 11px; padding-left: 5px; text-align: left;" align="left" valign="top" width="30%">'+ KeyText + '</td>' +      
      '<td style="color: #666766; font-size: 12px; padding-right: 5px; padding-left: 5px; text-align: justify;" align="left" valign="top" width="60%">'+ KeyValue+ '</td>' +          
      '</tr>'      
     FROM #FinalRecordList      
         
     SET @tableHTML =      
      N' <table style="width: 100%;">'       
       + @Table + N'</table>'      
          
    END      
      
   drop table #FinalRecordList      
     
  SELECT TOP 1      
    @ContractorName = CONCAT(CM.FirstName,' ',CM.LastName),          
    @RequirementClient = client.ClientName,          
    @EmailTo = CONCAT(@EmailTo,';',UM.UserEmail),      
    @EmailCC = CONCAT(@EmailCC,@CurrentUserEmail,';',UM.UserEmail) -- Added by Nipul on 06/26/2019      
    ,@ClientID=RM.ClientID      
   FROM EmploymentOfferAcceptedTXN eTXN WITH(NOLOCK)      
   LEFT JOIN ContractorTerminationRequest CTR WITH(NOLOCK)      
    ON  CTR.EmploymentOATXNID=eTXN.EmploymentOATXNID         
   INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)      
    ON OAT.OfferAcceptedTXNID=eTXN.OfferAcceptedTXNID      
   INNER JOIN MultipleSelection MS WITH(NOLOCK)      
    ON MS.MultipleSelectionID=OAT.MultipleSelectionID         
   INNER JOIN Selection S WITH(NOLOCK)      
    ON  MS.SelectionID=s.SelectionID      
   INNER JOIN vw_CandidateBasicDetail CM WITH(NOLOCK)      
    ON  CM.CandidateID=S.CandidateID      
   INNER JOIN RequirementMaster RM WITH(NOLOCK)      
    ON  RM.RequirementID=S.RequirementID      
   left JOIN RequirementUserTxn RUT WITH(NOLOCK)      
    ON RUT.RequirementID = RM.RequirementID      
   left JOIN UserMaster UM WITH(NOLOCK)      
    ON UM.UserID = RUT.AccountManager      
   left JOIN UserMaster TLUM WITH(NOLOCK)      
    ON TLUM.UserID = RUT.TeamLead         
   INNER JOIN ClientMaster client WITH(NOLOCK)      
    ON client.ClientID=RM.ClientID         
   WHERE eTXN.EmploymentOATXNID=@EmploymentOATXNID      
    AND eTXN.CompanyID = @CompanyID      
   ORDER BY CTR.EmploymentOATXNID DESC      
      
   IF(@EmailBody IS NOT NULL)      
   BEGIN          
    DECLARE @EmailText VARCHAR(MAX)      
    SET @EmailText=@EmailBody      
      
    IF(@ClientID=110)--in-house      
     BEGIN      
      SET @EmailCC= CONCAT(@EmailCC,';',@SystemAdminEmail)      
     END      
      
    SET @EmailText=REPLACE(@EmailText,'#ContractorName#',ISNULL(@ContractorName,''))          
    SET @EmailText=REPLACE(@EmailText,'#Supplier#',ISNULL(@RequirementClient,''))      
    SET @EmailText=REPLACE(@EmailText,'#WorkOrder#',ISNULL(@WorkOrder,''))      
          
    SET @EmailText=REPLACE(@EmailText,'#OriginalAssignmentEndDate#',ISNULL(CONVERT(VARCHAR(12),@OriginalAssignmentEndDate,101) ,'--'))      
    SET @EmailText=REPLACE(@EmailText,'#ActualAssignmentEndDate#',ISNULL(CONVERT(VARCHAR(12),@ActualAssignmentEndDate,101) ,'--'))      
      
    SET @EmailText=REPLACE(@EmailText,'#ReasonforTermination#',CONCAT(ISNULL(@ReasonForTerminationText+' - ',''),ISNULL(@ReasonforTermination,'')))--CABID:10902  
    SET @EmailText=REPLACE(@EmailText,'#IsCandidateNotified#',ISNULL(@IsCandidateNotified,''))      
    SET @EmailText=REPLACE(@EmailText,'#IsItemsReturned#',ISNULL(@IsItemsReturned,''))      
    SET @EmailText=REPLACE(@EmailText,'#Notes#',ISNULL(@Notes,''))      
    SET @EmailText=REPLACE(@EmailText,'#NotifyDate#',ISNULL(CONVERT(VARCHAR(12),@NotifyDate,101) ,'--'))      
              
    --SET @EmailText=REPLACE(@EmailText,'#Items#',ISNULL(@tableHTML,'Not Any Item to be collect'))   
 SET @EmailText = REPLACE(@EmailText,'#Items#',  
    CASE   
        WHEN LTRIM(RTRIM(@tableHTML)) = '' OR @tableHTML IS NULL THEN 'We have no items to be collected at this time.'  
        ELSE @tableHTML  
    END)  
           
    SET @EmailText=REPLACE(@EmailText,'#ExtNo#','Ext:'+ ISNULL(@Ext,''))      
    SET @EmailText=REPLACE(@EmailText,'#UserEmail#',ISNULL(@CurrentUserEmail,''))      
    SET @EmailText=REPLACE(@EmailText,'#UserName#',ISNULL(@CurrentUserName,''))     
     
 SET @EmailText=REPLACE(@EmailText,'#StartDate#',ISNULL(@StartDate,'')) --CABID:10616    
 SET @EmailText=REPLACE(@EmailText,'#BillRate#',ISNULL(@BillRate,''))   --CABID:10616    
 SET @EmailText=REPLACE(@EmailText,'#PayRate#',ISNULL(@PayRate,''))     --CABID:10616    
    
 --replace value in Subject --CABID:10902  
 SET @Subject=REPLACE(@Subject,'#ContractorName#',ISNULL(@ContractorName,''))  
 SET @Subject=REPLACE(@Subject,'#RequirementCode#',ISNULL(@RequirementCode,''))  
 SET @Subject=REPLACE(@Subject,'#Supplier#',ISNULL(@RequirementClient,''))  
      
      
    DECLARE @EID INT=0      
    EXEC Beta_usp_IU_EmailNotificationToUser        
     @EmailTo, -- To      
     NULL, -- @EmailCC, -- BCC -- Added by Nipul on 06/26/2019      
     @EmailCC, -- CC -- Added by Nipul on 06/26/2019      
     @Subject,      
     @EmailText,      
     @FromEmailID,      
     @UserID,      
     @CompanyID,      
     @EID OUTPUT      
   END      
      
         
  SET NOCOUNT OFF      
 END TRY      
      
 BEGIN CATCH      
  EXEC uspErrorHandling      
 END CATCH;      
END

GO

