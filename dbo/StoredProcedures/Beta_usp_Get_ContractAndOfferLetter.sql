  
                   
       
     
  
  
  
  
CREATE PROCEDURE [Beta_usp_Get_ContractAndOfferLetter]    
-- =============================================    
-- Author:  Haresh Kyada    
-- Create date: 04-12-2015    
-- Description: Get the candidate and req details for generate contract    
-- Parameters : Exec [Beta_usp_Get_ContractAndOfferLetter]      
    
--SrNo UpdatedDate   UpdateBy    DESC    
--1  03-Nov-2023   Shailesh Desai   SELECT CountryID and JobTypeID    
--2  11-Jan-2024   Kruti Tur    Added vwrl.StateID to bring statewise canada contract - 10097    
--3  02-DEC-2024   Haresh Kyada   CandidateContacttxn LEft join 
--4	 19-AUG-2025	Aravindhan	  client detail under Contract tab replaced as	
--									client address/zipcode from Req/Job address/zipcode discussion with Amit  CAB : 12012
-- =============================================    
@OfferAcceptedID INT =0    
,@SubContractTypeID INT =0    
,@CompanyID TINYINT=0    
AS     
BEGIN    
 BEGIN TRY    
 SET NOCOUNT ON;    
 DECLARE @VendorID int =0    
     
 select @VendorID=VendorID from OfferAcceptedContractTXN with(nolock)    
  where OfferAcceptedID=@OfferAcceptedID    
  and SubContractTypeID=@SubContractTypeID    
    
    
  SELECT     
   @SubContractTypeID as SubContractTypeID    
   ,ss.SelectionID    
   ,ms.ActionTaken AS ActionID    
   ,oam.OfferAcceptedID    
       
    
   ,OAM.BillRateFromClient     
   ,OAM.PayRateToCandidate     
   ,OAM.PayRateTypeID     
    
   --,rt.BillRateFromClient --requirement updated on 06/07/2021 before that offer accepted    
   --,RT.PayRateToCandidate --requirement updated on 06/07/2021 before that offer accepted    
   --,RT.PayRateTypeID --requirement updated on 06/07/2021 before that offer accepted    
    
    
   ,oam.ContractTypeID    
   ,CONVERT(VARCHAR(15),OfferAcceptedStartDate,101)AS OfferAcceptedStartDate    
   ,ss.RequirementID    
   ,ss.CandidateID    
   ,rm.RequirementCode    
   ,rm.RequirementDuration    
   ,rm.JobTitleID    
   ,jtm.JobTitleText    
   ,client.ClientName    
   ,rma.address1 as ClientAddress    
   ,rma.MainAddress as ClientLocation    
   ,rma.ZIPCode as CCZIPCode    
   ,rma.ZIPCodeID as CCZIPCodeID    
   ,rma.MainAddress AS CCZIPCodeMain    
   ,rst.RequirementHoursPerWeek    
       
   ,ClientZipCode=clientAddress.ZIPCode    
   ,ClientZipCodeID=clientAddress.ZIPCodeID    
   ,ClientZipCodeMain=clientAddress.MainAddress    
   ,ActualClientAddress=clientAddress.address1    
    
   --06/16/2021 - After conversion with Jason and Team    
   --,ClientZipCode=rma.ZIPCode    
   --,ClientZipCodeID=rma.ZIPCodeID    
   --,ClientZipCodeMain=rma.MainAddress    
   --,ActualClientAddress=rma.address1    
    
   ,cm.Prefix    
   ,cm.FirstName    
   ,cm.MiddleName    
   ,cm.LastName    
   ,CM.Home    
   ,cm.Mobile    
   ,cm.Fax    
   ,cm.Work       
   ,cm.Email    
   ,SSN=CASE WHEN HBDC.ApplicableSSN IS NOT NULL THEN HBDC.ApplicableSSN ELSE  cm.SSN  END     
   ,cma.address1 AS Address1    
   ,cma.address2 AS Address2    
   ,cma.MainAddress    
   ,cma.ZIPCode    
   ,cma.ZIPCodeID    
   ,cma.CountryShortName    
   ,@VendorID AS VendorID    
   ,VendorName=(SELECT VendorName FROM VendorMaster WITH(NOLOCK) WHERE VendorID=@VendorID AND CompanyID=@CompanyID)    
   ,CONVERT(VARCHAR(15),Emp.EmploymentStartDate,101)AS EmploymentStartDate    
   ,ESD.SupervisorName    
   ,PaidHolidays    
   ,VacationHolidays    
   ,OAC.PaymentCycleID as PaymentCycleID    
   ,rm.JobTypeID    
   ,ISNULL(rm.CountryID,1) AS CountryID    
   ,vwrl.StateID    
   FROM OfferAcceptedMaster oam WITH(NOLOCK)    
    INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)    
     ON oTxn.OfferAcceptedID=oam.OfferAcceptedID    
    LEFT JOIN EmploymentOfferAcceptedTXN eoTxn WITH(NOLOCK)    
     on eoTxn.OfferAcceptedTXNID=oTxn.OfferAcceptedTXNID    
    LEFT JOIN Employment Emp WITH(NOLOCK)    
     on Emp.EmploymentOATXNID=eoTxn.EmploymentOATXNID    
    LEFT JOIN EmploymentSupervisorDetail ESD WITH(NOLOCK)    
     ON ESD.EmploymentOATXNID=EMP.EmploymentOATXNID    
    
    INNER JOIN MultipleSelection ms WITH(NOLOCK)    
     ON ms.MultipleSelectionID=oTxn.MultipleSelectionID    
    INNER JOIN  Selection ss WITH(NOLOCK)    
     ON ss.SelectionID=ms.SelectionID    
    INNER JOIN  CandidateMaster cm WITH(NOLOCK)    
     ON cm.CandidateID=ss.CandidateID    
    LEFT JOIN  CandidateContactTxn cct WITH(NOLOCK)    
     ON cct.CandidateID=cm.CandidateID    
    LEFT JOIN  Beta_vw_AddressDetail cma WITH(NOLOCK)    
     ON cma.AddressID=cct.AddressID    
        
        
    
    INNER JOIN  RequirementMaster rm WITH(NOLOCK)    
     ON rm.RequirementID=ss.RequirementID    
    LEFT OUTER JOIN vw_RequirementLocation vwrl WITH(NOLOCK)    
       ON vwrl.RequirementID = rm.RequirementID    
    LEFT JOIN  JobTitleMaster jtm WITH(NOLOCK)    
     ON jtm.JobTitleID=rm.JobTitleID    
    INNER JOIN  ClientMaster client WITH(NOLOCK)    
     ON client.ClientID=rm.ClientID    
    LEFT JOIN RequirementRate RT WITH(NOLOCK)    
     ON RT.RequirementID=RM.RequirementID    
    LEFT JOIN  RequirementLocation rl WITH(NOLOCK)    
     ON rl.RequirementID=RM.RequirementID    
    LEFT JOIN Beta_vw_AddressDetail rma WITH(NOLOCK)    
     ON rma.AddressID=rl.AddressID    
    LEFT JOIN ClientAddressTxn caTxn WITH(NOLOCK)    
     ON caTxn.ClientID=RM.ClientID    
    LEFT JOIN Beta_vw_AddressDetail clientAddress WITH(NOLOCK)    
     ON clientAddress.AddressID=caTxn.AddressID    
    LEFT JOIN RequirementShiftTimings rst WITH (NOLOCK)     
     ON rst.RequirementID = rm.RequirementID    
    LEFT OUTER JOIN HiringBackgroundAndDrugCheck HBDC WITH(NOLOCK)    
     ON hbdc.OfferAcceptedID=oam.OfferAcceptedID    
    LEFT JOIN OfferAcceptedContractTXN OAC WITH(NOLOCK)      
     ON oam.OfferAcceptedID=OAC.OfferAcceptedID    
    LEFT JOIN InHouseConsultantHolidayTxn ICH WITH(NOLOCK)    
     ON ICH.OfferAcceptedContractTxnID=OAC.OfferAcceptedContractTxnID    
  WHERE oam.OfferAcceptedID=@OfferAcceptedID    
   AND oam.CompanyID=@CompanyID    
 END TRY           
    BEGIN CATCH    
    EXEC dbo.uspErrorHandling     
 END CATCH;    
END

GO

