CREATE PROCEDURE [dbo].[Beta_usp_Get_Generated_OfferAccepted_Contract]                      
-- =============================================                      
-- Author  : HARESH KYADA                      
-- Create date : 02/06/20169                      
-- Description : ContractMaster for individual and generate contract notes as PDF                 
                      
/*                      
----------------------------------------------------------------------------------------------------                      
Update History :-                      
----------------------------------------------------------------------------------------------------                      
SrNo.       UpdatedDate     UpdatedBy           Description                      
1.   17 Oct 2023     Kunal    Changed size billrate/payrate to DECIMAL(18,2)                      
2.   07 Nov 2023     Shailesh Desai      Changes Ireland Contract letter select                      
3.   13 Dec 2023     Kruti tur   Added canada employment agreement while clicking on generate contract button - 10097                         
4.   03 Jan 2024     Kruti Tur   Separated contract templates for canada states : Ontario,British Columbia,Alberta & General(rest states)                      
5.   09 Jan 2024     Kruti Tur   DECLARED @SubContractIDCanada to make SubContractTypeID dynamic                      
6.   30 Jan 2024     Kruti Tur   Added #CandidatePayRate# & #PayRateType# for canada contract - 10184                      
7.   26 Sept 2024    Srishti Gaur  Changed  @VendorName size 20 to 255                    
8.   02-DEC-2024     Haresh Kyada  VendorName Isnull Check                
9.   05-MARCH-2025   Shailesh Desai  Puerto Rico State Remove 401k from Latter           
10.   18-Mar-2025  Srishti Gaur  Making Currency Symbol dynamic          
11.   06-Aug-2025  Shailesh Desai  Changes for adding space after City,   
12.   18-Sep-2025  Jaimin Patel  Changes for Contract notes as per cab 11978   
*/                      
-- =============================================                      
@OfferAcceptedContractTxnID INT=0                      
,@SelectionID INT=0                      
,@ActionID INT=0                       
,@ContractNoteType VARCHAR(50)=NULL                      
,@SubContractTypeID INT=0                      
,@ContractListBindID INT=0                       
,@LetterType INT=0                      
,@TodaysDate VARCHAR(50)=NULL                      
,@CandidateID INT=0                      
,@Prefix VARCHAR(50)=NULL                      
,@FirstName VARCHAR(50)=NULL                      
,@MiddleName VARCHAR(50)=NULL                      
,@LastName VARCHAR(50)=NULL                      
,@Address1 VARCHAR(200)=NULL                      
,@Address2 VARCHAR(200)=NULL                      
,@ZIPCode VARCHAR(20)=NULL                      
,@ZIPCodeID INT=0                      
,@SSN VARCHAR(50)=NULL                      
,@Home VARCHAR(50)=NULL                      
,@Mobile VARCHAR(50)=NULL                      
,@Work VARCHAR(50)=NULL                      
,@Fax VARCHAR(50)=NULL                      
,@Email VARCHAR(255)=NULL                      
                      
,@RequirementID INT=0                      
,@RequirementDuration VARCHAR(50) =NULL                      
,@JobTitleText  VARCHAR(100)=NULL                      
,@JobTitleID INT=0                      
,@ClientName VARCHAR(200)=NULL                      
,@ClientAddress VARCHAR(200) =NULL                      
,@ClientLocation VARCHAR(200)=NULL                      
,@CCZIPCode VARCHAR(20)=NULL                      
,@CCZIPCodeID INT=0                      
--,@PayRateToCandidate DECIMAL(9,2)=NULL                      
,@PayRateToCandidate DECIMAL(18,2)=NULL                      
,@PayRateTypeID INT=0                      
--,@BillRateFromClient DECIMAL(9,2)=NULL                      
,@BillRateFromClient DECIMAL(18,2)=NULL                      
,@OfferAcceptedID INT=0                       
,@OfferAcceptedStartDate  VARCHAR(20)=NULL                      
,@ContractTypeID INT=0                      
,@ContractID INT=0                      
,@VendorID INT=0                       
,@VendorName VARCHAR(255)=NULL                      
,@OrganizationName VARCHAR(200)=NULL                      
,@VendorAliasText VARCHAR(100)=NULL                      
,@VendorAddress VARCHAR(200)=NULL                      
,@VendorZIPCode VARCHAR(20)=NULL                      
,@VendorZIPCodeID INT=0                       
,@VendorTINumber VARCHAR(50)=NULL                      
,@CompanyID TINYINT = 0                      
,@ActualClientAddress VARCHAR(200)=NULL                  
,@ClientZipCode VARCHAR(20)=NULL                      
,@ClientZipCodeID  INT=0                       
,@ClientZipCodeMain VARCHAR(200)=NULL                      
,@RequirementWeeklyHours INT=0                      
,@EmploymentStartDate DATETIME                    
,@EmploymentSupervisorName VARCHAR(250)                      
,@PaidHolidays INT=0                      
,@VacationHolidays INT=0                      
,@PaymentCycleID INT=0                      
AS                   
BEGIN                      
 BEGIN TRY                      
  SET NOCOUNT ON;                      
  DECLARE @Notes NVARCHAR(MAX)                      
                      
  DECLARE @PayRateTypeText VARCHAR(50)=NULL                      
    SELECT @PayRateTypeText=PayRateTypeText                      
      FROM PayRateTypeMaster WITH(NOLOCK) WHERE PayRateTypeID=@PayRateTypeID AND @CompanyID=@CompanyID                      
                      
 Declare @PuertoRicoStateID INT = 0;              
 SELECT @PuertoRicoStateID = KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText='RCI.PuertoRicoStateID'              
               
 DECLARE @StateID INT = 0;              
 SELECT @StateID = StateID FROM Beta_vw_AddressDetail WITH(NOLOCK) WHERE ZIPCodeID = @CCZIPCodeID              
                
  DECLARE @CandidateBaseAddress VARCHAR(200)=NULL                      
  ,@CandidateCity   VARCHAR(50)=NULL                      
  ,@CandidateState  VARCHAR(50)=NULL                      
  ,@CandidateZipcode VARCHAR(20)=NULL                      
  ,@CandidateStateAndZipcode VARCHAR(100)=NULL                      
  ,@ClientBaseAddress VARCHAR(250)=NULL                      
  ,@CandidateFullAddress VARCHAR(500)=NULL                      
  ,@EmploymentENDDate DATETIME                      
  ,@RequirementStateName VARCHAR(100) = NULL                      
  ,@Ontario int = null                      
  ,@BritishColumbia int = null                      
  ,@Alberta int = null                      
  ,@CurrencySymbol NVARCHAR(5)               
            
  DECLARE @SubContractIDCanada int = 0                      
  DECLARE @OntarioContractId int = 0                      
  DECLARE @BritishColumbiaContractId int = 0                      
  DECLARE @AlbertaContractId int = 0                      
                      
  SELECT @SubContractIDCanada = keyvalue FROM Appconfig WHERE keytext='CanadaSubContractTypeID'                       
                      
  SELECT @EmploymentENDDate = OfferAcceptedEndDate                       
   FROM OfferAcceptedMaster WITH(NOLOCK)                       
   WHERE OfferAcceptedID = @OfferAcceptedID           
             
   SELECT           
  @CurrencySymbol = ISNULL(CMs.CurrencySymbol , '$')          
       from RequirementMaster RM WITH(NOLOCK)                      
    Inner JOIN CurrencyMaster CMs WITH(NOLOCK) ON CMs.CountryID = RM.CountryID          
     where RM.RequirementID = @RequirementID           
                        
  SELECT @CandidateBaseAddress =CityName + ', '+ StateShortName                      
     ,@CandidateCity=CityName                         
     ,@CandidateState= StateName                      
     ,@CandidateZipcode=ZIPCode                      
     ,@CandidateStateAndZipcode=StateName+ ' '+ ZIPCode               
     ,@CandidateFullAddress=replace(ISNULL(@Address1,'')+','+isnull(@Address2,'')+', '+ CityName+', '+StateShortName+' '+Zipcode,',,',',')                      
     FROM Beta_vw_AddressDetail WITH(NOLOCK)                      
     WHERE ZIPCodeID=@ZIPCodeID                        
                                   
    SELECT @ClientBaseAddress =CityName + ', '+ StateShortName from Beta_vw_ZipcodeDetail WITH(NOLOCK)               
     WHERE ZIPCodeID=@CCZIPCodeID                       
                      
    SELECT @ClientZipCodeMain =CityName + ', '+ StateShortName from Beta_vw_ZipcodeDetail WITH(NOLOCK)                      
     WHERE ZIPCodeID=@ClientZipCodeID                       
                      
                
  IF @LetterType=3 --lettr type 3 is get the notes from contractmaster table                      
   BEGIN                      
                      
        select  @RequirementStateName = am.StateID          
       from RequirementMaster RM WITH(NOLOCK)                      
    LEFT OUTER JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = rm.RequirementID                      
    LEFT OUTER JOIN Beta_vw_AddressDetail am WITH (NOLOCK) ON rl.AddressID = am.AddressID           
     where RM.RequirementID = @RequirementID                      
                      
       SELECT @Ontario=KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText='ContractDocumentCanada.Ontario'                      
    SELECT @BritishColumbia=KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText='ContractDocumentCanada.BritishColumbia'                      
    SELECT @Alberta=KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText='ContractDocumentCanada.Alberta'                      
                           
    IF @RequirementStateName = @Ontario                       
    begin                      
     Select @ContractID =  ContractID  from ContractMaster WITH(NOLOCK) where ContractName like 'Canada Employment Agreement - Ontario'                      
    end                       
    IF @RequirementStateName = @BritishColumbia                       
    begin                      
     Select @ContractID =  ContractID  from ContractMaster WITH(NOLOCK) where ContractName like 'Canada Employment Agreement - British Colambiia'                      
    end                       
    IF @RequirementStateName = @Alberta                       
    begin                      
     Select @ContractID =  ContractID  from ContractMaster WITH(NOLOCK) where ContractName like 'Canada Employment Agreement - Alberta'                      
    end                       
                          
    SELECT @Notes=cm.ContractNote FROM  ContractMaster CM WITH(NOLOCK) WHERE CM.ContractID=@ContractID                      
    AND CM.CompanyID=@CompanyID                      
   END                      
  ELSE                      
   BEGIN                      
    SELECT @Notes=OLM.OfferLetterNote FROM  OfferLetterMaster OLM WITH(NOLOCK) WHERE OLM.OfferLetterTypeID=@LetterType                      
    AND OLM.CompanyID=@CompanyID AND OLM.OfferLetterID=@ContractID                      
   END                      
                        
  --replace variable                      
  DECLARE @HiringManager VARCHAR(250)                      
  SELECT @HiringManager =CHM.ClientHiringManagerName                      
  FROM RequirementHiringManagerTxn RHMT WITH(NOLOCK)                      
   inner join ClientHiringManagerMaster CHM on chm.ClientHiringManagerID=rhmt.ClientHiringManagerID                      
  WHERE RequirementID=@RequirementID AND RHmt.CompanyID=@CompanyID                       
                      
                      
                      
                      
                      
  DECLARE @ReqAddress VARCHAR(500)=NULL,@ActualClientLocation VARCHAR(500)=NULL,@PaymentCycle varchar(100)=NULL                      
                        
  SET @ReqAddress=ISNULL(@ClientAddress,'') + CASE WHEN LEN(@ClientAddress)>0 THEN +', ' ELSE +' ' END+ISNULL(@ClientBaseAddress,'') +' '+ISNULL(@CCZIPCode,'')                      
  SET @ActualClientLocation=ISNULL(@ActualClientAddress,'') + CASE WHEN LEN(isnull(@ActualClientAddress,''))>0 THEN +', '                       
   ELSE                       
    +' ' END +ISNULL(@ClientZipCodeMain,'') +' '+ISNULL(@ClientZipCode,'')                      
                      
  SET @PaymentCycle=CASE WHEN @PaymentCycleID=1 THEN 'Weekly'                       
       WHEN @PaymentCycleID=2 THEN 'BiWeekly'                      
       WHEN @PaymentCycleID=3 THEN 'Monthly'                      
       ELSE 'BiWeekly' END                      
                      
  SET @ActualClientAddress=ISNULL(@Address1,'') + CASE WHEN LEN(@Address1)>0 THEN +', ' END                      
                      
  SET @Notes = REPLACE(@Notes,'#HiringManager#', ISNULL(@HiringManager,''))           
  SET @Notes = REPLACE(@Notes,'#CurrencySymbol#', ISNULL(@CurrencySymbol,''))                      
  SET @Notes = REPLACE(@Notes,'#CandidateName#', ISNULL(@FirstName,'') + ' ' + ISNULL(@LastName,''))                      
  SET @Notes = REPLACE(@Notes,'#CandidateAddress1#', ISNULL(@Address1,''))                      
  SET @Notes = REPLACE(@Notes,'#CandidateAddress2#', ISNULL(@Address2,''))                      
  SET @Notes = REPLACE(@Notes,'#CandidateCity#', ISNULL(@CandidateCity,''))                      
  SET @Notes = REPLACE(@Notes,'#CandidateState#', ISNULL(@CandidateState,''))                      
  SET @Notes = REPLACE(@Notes,'#CandidateZipcode#', ISNULL(@CandidateZipcode,''))  
  SET @Notes = REPLACE(@Notes,'#CandidateMobile#',  ISNULL(@Mobile,''))                      
  SET @Notes = REPLACE(@Notes,'#CandidateHome#',  ISNULL(@Home,''))                      
  SET @Notes = REPLACE(@Notes,'#CandidateFax#',  ISNULL(@Fax,''))                      
  SET @Notes = REPLACE(@Notes,'#CandidateEmail#',ISNULL(@Email,''))                      
  SET @Notes = REPLACE(@Notes,'#CandidateAddress#',ISNULL(@CandidateFullAddress,''))                      
  SET @Notes = REPLACE(@Notes,'#StateAndZipcode#',replace(ISNULL(@CandidateStateAndZipcode,''),',,',',') )                      
                        
  SET @Notes = REPLACE(@Notes,'#JobTitleText#', ISNULL(@JobTitleText,''))                      
  SET @Notes = REPLACE(@Notes,'#Requirementduration#', ISNULL(@RequirementDuration,''))                      
  SET @Notes = REPLACE(@Notes,'#EmploymentStartDate#',ISNULL(convert(varchar(12),@EmploymentStartDate,101),''))                      
  SET @Notes = REPLACE(@Notes,'#EmploymentSupervisorName#', ISNULL(@EmploymentSupervisorName,''))                      
  SET @Notes = REPLACE(@Notes,'#RequirementWeeklyHours#',ISNULL(@RequirementWeeklyHours,''))                     
  SET @Notes = REPLACE(@Notes,'#RequirementPayRateToCandidate#', @PayRateToCandidate)                      
  SET @Notes = REPLACE(@Notes,'#TentativeStartDate#', ISNULL(CONVERT(VARCHAR(12),@OfferAcceptedStartDate,101),''))                      
  SET @Notes = REPLACE(@Notes,'#RequirementLocation#',ISNULL(@ReqAddress,''))                      
  SET @Notes = REPLACE(@Notes,'#ClientName#', ISNULL(@ClientName,''))                      
  SET @Notes = REPLACE(@Notes,'#ActualClientLocation#', replace(ISNULL(@ReqAddress,''),',,',', '))                      
  SET @Notes = REPLACE(@Notes,'#RequirementRateType#', ISNULL(@PayRateTypeText,''))                      
  SET @Notes = REPLACE(@Notes,'#RequirementPayRateToCandidate#',ISNULL(@PayRateToCandidate,'') )                      
  SET @Notes = REPLACE(@Notes,'#OnBoardingTentativeStartdate#', ISNULL(@OfferAcceptedStartDate,''))                      
                        
  SET @Notes = REPLACE(@Notes,'#StartDate#', ISNULL(@OfferAcceptedStartDate,''))                      
  SET @Notes = REPLACE(@Notes,'#DateTimeNow#', @TodaysDate)                      
  SET @Notes = REPLACE(@Notes,'#EndDate#', ISNULL(convert(varchar(12),@EmploymentENDDate,101),''))                          
  SET @Notes = REPLACE(@Notes,'#ClientAddress#', ISNULL(@ClientName,'')+' - ' + ISNULL(@ClientAddress,'') + CASE WHEN @ClientAddress IS NOT NULL OR @ClientAddress<>'' THEN +', ' ELSE +' ' END+ISNULL(@ClientBaseAddress,'') +' '+ISNULL(@CCZIPCode,''))     
   
     
  IF(@PuertoRicoStateID = @StateID)              
  BEGIN              
 SET @Notes = REPLACE(@Notes,'and 401(k)', '')              
  END              
                 
                      
  --end of replace                      
  select @VendorName = (select VendorName from VendorMaster where VendorID = @VendorID);    
IF @LetterType=2 --Letter Type ==Purchase Order                      
   BEGIN                      
    SET @Notes = REPLACE(@Notes,'#TodaysDate#', ISNULL(@TodaysDate,''))                      
    SET @Notes = REPLACE(@Notes,'#VendorName#', ISNULL(@VendorName,''))                      
    SET @Notes = REPLACE(@Notes,'#CandidateName#', ISNULL(@FirstName,'')+ ' '+ ISNULL(@MiddleName,'') + ' ' + ISNULL(@LastName,''))                    
    SET @Notes = REPLACE(@Notes,'#CurrencySymbol#', ISNULL(@CurrencySymbol,''))                                 
    --SET @Notes = REPLACE(@Notes,'#ClientLocation#', ISNULL(@ClientName,'')+' - '+ISNULL(@ClientBaseAddress,'')+' '+ISNULL(@CCZIPCode,''))                           
    SET @Notes = REPLACE(@Notes,'#ClientLocation#', ISNULL(@ClientName,'')+' - ' + ISNULL(@ClientAddress,'') + CASE WHEN @ClientAddress IS NOT NULL OR @ClientAddress<>'' THEN +', ' ELSE +' ' END+ISNULL(@ClientBaseAddress,'') +' '+ISNULL(@CCZIPCode,''))   
   
          
    SET @Notes = REPLACE(@Notes,'#CandidatePayRate#', ISNULL(CONVERT(VARCHAR(50),@PayRateToCandidate),''))                      
                          
  SET @Notes = REPLACE(@Notes,'#PayRateType#', ISNULL(@PayRateTypeText,''))                      
    SET @Notes = REPLACE(@Notes,'#StartDate#', ISNULL(@OfferAcceptedStartDate,''))                      
                      
    SELECT @Notes AS Notes                      
   END                      
  ELSE IF @SubContractTypeID=1 OR @LetterType=1 -- contract Type== employment agreemant OR LetterType==Confirmation                      
   BEGIN                      
    DECLARE @Initial VARCHAR(3)=NULL                      
                      
    SET @Notes = REPLACE(@Notes,'#VendorName#', ISNULL(@VendorName,''))                      
    SET @Notes = REPLACE(@Notes,'#SSN#', ISNULL(@SSN,''))                      
    SET @Notes = REPLACE(@Notes,'#CandidateName#', ISNULL(@FirstName,'')+ ' '+ ISNULL(@MiddleName,'') + ' ' + ISNULL(@LastName,''))                      
    SET @Notes = REPLACE(@Notes,'#CandidateFirstName#', ISNULL(@FirstName,''))                           
    SET @Notes = REPLACE(@Notes,'#CurrencySymbol#', ISNULL(@CurrencySymbol,''))                      
    SET @Notes = REPLACE(@Notes,'#FirstName#', ISNULL(@FirstName,''))                      
    SET @Notes = REPLACE(@Notes,'#LastName#', ISNULL(@LastName,''))                      
                      
    SET @Initial=ISNULL(UPPER(LEFT(@FirstName, 1)),'')+ ISNULL(UPPER(LEFT(@MiddleName, 1)),'')+ISNULL(UPPER(LEFT(@LastName, 1)),'')                      
    SET @Notes = REPLACE(@Notes,'#Initial#', ISNULL(@Initial,''))                      
                          
                          
    SET @Notes = REPLACE(@Notes,'#City#', ISNULL(@CandidateBaseAddress,''))                      
    SET @Notes = REPLACE(@Notes,'#ZipCode#', ISNULL(@ZIPCode,''))                      
    SET @Notes = REPLACE(@Notes,'#CandidateAddress#', ISNULL(@Address1,'')+ CASE WHEN @Address1 IS NOT NULL OR @Address1<>'' THEN +', ' ELSE +' ' END+ ISNULL(@Address2,''))                      
    SET @Notes = REPLACE(@Notes,'#CandidateDesignation#', ISNULL(@JobTitleText,''))                      
                          
    SET @TodaysDate= DATENAME(MONTH, @TodaysDate) + RIGHT(CONVERT(VARCHAR(12), convert(date,@TodaysDate), 107), 9)                      
    SET @Notes = REPLACE(@Notes,'#TodaysDate#', ISNULL(@TodaysDate,''))                      
    SET @Notes = REPLACE(@Notes,'#StartDate#', ISNULL(@OfferAcceptedStartDate,''))                 
    SET @Notes = REPLACE(@Notes,'#CandidatePayRate#', ISNULL(CONVERT(VARCHAR(50),@PayRateToCandidate),''))                      
                          
    SET @Notes = REPLACE(@Notes,'#PayRateType#', ISNULL(@PayRateTypeText,''))                      
    SET @Notes = REPLACE(@Notes,'#Duration#', ISNULL(@RequirementDuration,''))                      
    SET @Notes = REPLACE(@Notes,'#ClientLocation#', ISNULL(@ClientName,'')+' - ' + ISNULL(@ClientAddress,'') + CASE WHEN @ClientAddress IS NOT NULL OR @ClientAddress<>'' THEN +', ' ELSE +' ' END+ISNULL(@ClientBaseAddress,'') +' '+ISNULL(@CCZIPCode,''))  
    
           
    SET @Notes = REPLACE(@Notes,'#VacationHolidays#', ISNULL(@VacationHolidays,0))                      
    SET @Notes = REPLACE(@Notes,'#PaidHolidays#', ISNULL(@PaidHolidays,0))                      
    SET @Notes = REPLACE(@Notes,'#EmploymentStartDate#',ISNULL(convert(varchar(12),@EmploymentStartDate,101),''))                      
    SET @Notes = REPLACE(@Notes,'#PaymentCycle#',ISNULL(@PaymentCycle,''))                      
                      
    SELECT @Notes AS Notes                      
       END                      
  ELSE IF @SubContractTypeID=2 --Contract Type==C2c                      
   BEGIN                      
    DECLARE @VendorBaseAddress VARCHAR(200)=NULL                      
    SELECT @VendorBaseAddress= BaseAddress from Beta_vw_ZipcodeDetail WITH(NOLOCK)                      
     WHERE ZIPCode=@VendorZIPCode                       
    SET @Notes = REPLACE(@Notes,'#TodaysDate#', @TodaysDate)                      
    SET @Notes = REPLACE(@Notes,'#VendorName#', ISNULL(@VendorName,''))                      
    SET @Notes = REPLACE(@Notes,'#VendorAlias#', ISNULL(@VendorAliasText,''))                           
    SET @Notes = REPLACE(@Notes,'#VendorAddress#', ISNULL(@VendorBaseAddress + '',''))                      
    SET @Notes = REPLACE(@Notes,'#TaxID#', ISNULL(@VendorTINumber,''))                      
    SET @Notes = REPLACE(@Notes,'#CurrencySymbol#', ISNULL(@CurrencySymbol,''))                      
            
    SELECT @Notes AS Notes                      
   END                      
  ELSE IF @SubContractTypeID=3 --contract type == ExitbitA                      
   BEGIN                    
    SET @Notes = REPLACE(@Notes,'#CurrencySymbol#', ISNULL(@CurrencySymbol,''))                      
    SET @Notes = REPLACE(@Notes,'#TodaysDate#', @TodaysDate)                          
    SET @Notes = REPLACE(@Notes,'#CandidateName#', ISNULL(@Prefix,'')+ ' '+ISNULL(@FirstName,'')+ ' '+ ISNULL(@MiddleName,'') + ' ' + ISNULL(@LastName,''))                      
    SET @Notes = REPLACE(@Notes,'#CandidateAddress#', ISNULL(@Address1,'')+ CASE WHEN @Address1 IS NOT NULL OR @Address1<>'' THEN +', ' ELSE +' ' END+ ISNULL(@Address2,''))                      
    SET @Notes = REPLACE(@Notes,'#City#', ISNULL(@CandidateBaseAddress,''))                      
    SET @Notes = REPLACE(@Notes,'#State#', '')                      
    SET @Notes = REPLACE(@Notes,'#ZipCode#', ISNULL(@ZIPCode,''))                      
    SET @Notes = REPLACE(@Notes,'#CandidatePayRate#', ISNULL(CONVERT(VARCHAR(50),@PayRateToCandidate),''))                      
    SET @Notes = REPLACE(@Notes,'#CandidateBillRate#', ISNULL(CONVERT(VARCHAR(50),@BillRateFromClient),''))                      
                      
    SET @Notes = REPLACE(@Notes,'#PayRateType#', ISNULL(@PayRateTypeText,''))                      
                       
    SET @Notes = REPLACE(@Notes,'#VendorName#', ISNULL(@VendorName,''))                      
    --SET @Notes = REPLACE(@Notes,'#ClientLocation#', ISNULL(@ClientName,'')+' - '+ISNULL(@ClientBaseAddress,'') +' '+ISNULL(@CCZIPCode,''))                      
    SET @Notes = REPLACE(@Notes,'#ClientLocation#', ISNULL(@ClientName,'')+' - ' + ISNULL(@ClientAddress,'') + CASE WHEN @ClientAddress IS NOT NULL OR @ClientAddress<>'' THEN +', ' ELSE +' ' END+ISNULL(@ClientBaseAddress,'') +' '+ISNULL(@CCZIPCode,''))   
  
                 
    --  Vendor Rate calulation                                    
                      
    --//  Vendor Pay Rate Calculation                      
    --//  Bill = 32                      
    --//  Volume Discount = 2% of Bill                       
    --//  = 0.64                      
    --//  Actual Bill   = Bill – Volume Discount                       
    --//  = 32 - 0.64                       
    --//  = 31.36                      
    --//  Pay           = 14                      
    --//  Payroll Cost= 17% of Pay                       
    --//  = 2.38                      
    --//  Actual Pay = Pay + Payroll Cost                       
    --//                = 14+2.38                      
    --//                = 16.38                      
    --//  Difference  = Actual Bill- Actual Pay                       
    --//  = 31.36-16.38                       
    --//  = 14.98                      
    --//  Rangam Fee = 4                      
    --//  Macalpine (Vendor rate) = Difference – Rangam Fee (this is the rate to be given to Macalpine in the exhibit A)               
    --//                =14.98 – 4                      
    --//                = 10.98                      
    --//double volumeDiscount = Convert.ToDouble(colm.BillRateFromClient) * 0.02;                      
    --double calculatedActualBillRate = Convert.ToDouble(!string.IsNullOrEmpty(colm.BillRateFromClient) ? colm.BillRateFromClient : "0") - (Convert.ToDouble(!string.IsNullOrEmpty(colm.BillRateFromClient) ? colm.BillRateFromClient : "0") * 0.02);          
 
           
    --//double payRollCost = Convert.ToDouble(colm.PayRateToCandidate) * 0.17;                      
    --double calculatedActualPayRate = Convert.ToDouble(colm.PayRateToCandidate) + (Convert.ToDouble(colm.PayRateToCandidate) * 0.17);                      
          
    --//double diff = calculatedActualBillRate - calculatedActualPayRate;                      
    --//double vendorRate = (calculatedActualBillRate - calculatedActualPayRate) - 4;                      
    DECLARE @actulaRate DECIMAL(9,2)=NULL                      
    --DECLARE @calculatedActualBillRate DECIMAL(9,2)=NULL                       
    DECLARE @calculatedActualBillRate DECIMAL(18,2)=NULL                         
    DECLARE @VendorRate DECIMAL(9,2)=NULL                      
    SET @calculatedActualBillRate=@BillRateFromClient-(@BillRateFromClient *0.02)                      
    SET @actulaRate=@PayRateToCandidate+(@PayRateToCandidate*0.17)                      
    SET @VendorRate= (@calculatedActualBillRate-@actulaRate)-4                      
    SET @Notes = REPLACE(@Notes,'#VendorRate#', ISNULL(CONVERT(VARCHAR(50),@VendorRate),''))                      
                          
    SELECT @Notes AS Notes                      
   END                      
  ELSE IF @SubContractTypeID=7 --Contract Type==Permanent Contract                      
   BEGIN                      
                          
    SET @Notes = REPLACE(@Notes,'#DateTimeNow#', @TodaysDate)                      
    SET @Notes = REPLACE(@Notes,'#ClientAddress#',ISNULL(@ClientAddress,'') + CASE WHEN @ClientAddress IS NOT NULL OR @ClientAddress<>'' THEN +', ' ELSE +' ' END+ISNULL(@ClientBaseAddress,'') +' '+ISNULL(@CCZIPCode,''))                      
    SET @Notes = REPLACE(@Notes,'#ClientName#', ISNULL(@ClientName,''))                      
    SET @Notes = REPLACE(@Notes,'#Client#', ISNULL(@ClientName,''))           
 SET @Notes = REPLACE(@Notes,'#CurrencySymbol#', ISNULL(@CurrencySymbol,''))                      
          
    SELECT @Notes AS Notes                      
   END                      
  ELSE IF @SubContractTypeID = 8 --Contract Type==Ireland Contract                      
   BEGIN                      
    SET @Notes = REPLACE(@Notes,'#StartDate#', ISNULL(@OfferAcceptedStartDate,''))                      
    SET @Notes = REPLACE(@Notes,'#DateTimeNow#', @TodaysDate)                      
    SET @Notes = REPLACE(@Notes,'#EndDate#', ISNULL(@EmploymentENDDate,''))            
 SET @Notes = REPLACE(@Notes,'#CurrencySymbol#', ISNULL(@CurrencySymbol,''))                      
    SET @Notes = REPLACE(@Notes,'#ClientAddress#', ISNULL(@ClientName,'')+' - ' + ISNULL(@ClientAddress,'') + CASE WHEN @ClientAddress IS NOT NULL OR @ClientAddress<>'' THEN +', ' ELSE +' ' END+ISNULL(@ClientBaseAddress,'') +' '+ISNULL(@CCZIPCode,''))    
   
    
    SET @Notes = REPLACE(@Notes,'#ClientLocation#', ISNULL(@ClientName,'')+' - ' + ISNULL(@ClientAddress,'') + CASE WHEN @ClientAddress IS NOT NULL OR @ClientAddress<>'' THEN +', ' ELSE +' ' END+ISNULL(@ClientBaseAddress,'') +' '+ISNULL(@CCZIPCode,''))   
   
                   
    SELECT @Notes AS Notes                      
   END                      
                          
    ELSE IF @SubContractTypeID = @SubContractIDCanada --Contract Type==Canada Contract                      
   BEGIN                      
                          
   -- Ontario - ON - 218  | British Columbia - 222 | Alberta - 228         
    select  @RequirementStateName = am.StateID                      
       from RequirementMaster RM WITH(NOLOCK)                      
    LEFT OUTER JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = rm.RequirementID                      
    LEFT OUTER JOIN Beta_vw_AddressDetail am WITH (NOLOCK) ON rl.AddressID = am.AddressID                      
     where RM.RequirementID = @RequirementID                      
                      
    SELECT @Ontario=KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText='ContractDocumentCanada.Ontario'                      
    SELECT @BritishColumbia=KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText='ContractDocumentCanada.BritishColumbia'                      
    SELECT @Alberta=KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText='ContractDocumentCanada.Alberta'                      
                           
                      
    SELECT @OntarioContractId=KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText='ContractDocumentCanada.OntarioContractId'                      
    SELECT @BritishColumbiaContractId=KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText='ContractDocumentCanada.BritishColumbiaContractId'                      
    SELECT @AlbertaContractId=KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText='ContractDocumentCanada.AlbertaContractId'                      
                           
    IF @RequirementStateName = @Ontario                       
    BEGIN                      
     SELECT @ContractID =  @OntarioContractId                      
    END                       
    IF @RequirementStateName = @BritishColumbia                       
    BEGIN                      
     SELECT @ContractID =  @BritishColumbiaContractId                      
    END                       
    IF @RequirementStateName = @Alberta                       
    BEGIN                      
     SELECT @ContractID =  @AlbertaContractId                      
    END                        
                      
 SELECT @Notes=cm.ContractNote FROM  ContractMaster CM WITH(NOLOCK) WHERE CM.ContractID=@ContractID                      
    AND CM.CompanyID=@CompanyID                      
                      
     SET @Notes = REPLACE(@Notes,'#CandidateName#', ISNULL(@FirstName,'') + ' ' + ISNULL(@LastName,''))                      
     SET @Notes = REPLACE(@Notes,'#City#', ISNULL(@CandidateBaseAddress,''))                      
     SET @Notes = REPLACE(@Notes,'#ZipCode#', ISNULL(@ZIPCode,''))                      
     SET @Notes = REPLACE(@Notes,'#CandidateAddress#', ISNULL(@Address1,'')+ CASE WHEN @Address1 IS NOT NULL OR @Address1<>'' THEN +', ' ELSE +' ' END+ ISNULL(@Address2,''))                      
     SET @Notes = REPLACE(@Notes,'#StartDate#', ISNULL(@OfferAcceptedStartDate,''))                      
     SET @Notes = REPLACE(@Notes,'#DateTimeNow#', @TodaysDate)                      
     SET @Notes = REPLACE(@Notes,'#EndDate#', ISNULL(@EmploymentENDDate,''))   
     SET @Notes = REPLACE(@Notes,'#CurrencySymbol#', ISNULL(@CurrencySymbol,''))                                  
     SET @Notes = REPLACE(@Notes,'#CandidatePayRate#', ISNULL(CONVERT(VARCHAR(50),@PayRateToCandidate),''))                      
     SET @Notes = REPLACE(@Notes,'#PayRateType#', ISNULL(@PayRateTypeText,''))                      
                      
     SET @Notes = REPLACE(@Notes,'#CandidateName#', ISNULL(@FirstName,'') + ' ' + ISNULL(@LastName,''))                      
     SET @Notes = REPLACE(@Notes,'#City#', ISNULL(@CandidateBaseAddress,''))                      
                           
     SET @Notes = REPLACE(@Notes,'#JobTitleText#', ISNULL(@JobTitleText,''))                      
     SET @Notes = REPLACE(@Notes,'#TodayDate#', ISNULL(CONVERT(varchar, getdate(), 103),''))                      
     SET @Notes = REPLACE(@Notes,'#CandidateFirstName#',  ISNULL(@FirstName,''))                      
                           
    SELECT @Notes AS Notes                      
   END                      
  ELSE                       
                      
 begin                 
 SELECT @Notes AS Notes                      
 END                       
                      
 END TRY                      
                      
 BEGIN CATCH                      
  EXEC dbo.Usperrorhandling                      
 END CATCH;                      
END

GO

