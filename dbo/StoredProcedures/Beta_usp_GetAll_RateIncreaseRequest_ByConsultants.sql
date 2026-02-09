
CREATE PROCEDURE [dbo].[Beta_usp_GetAll_RateIncreaseRequest_ByConsultants]    
-- =============================================    
-- Author: HARESH KYADA    
-- Create date : 05-18-2019  
--SrNo. UpdatedDate           UpdatedBy            Description    
 --1.    28-march-2025      chaitali shinde        added all left join to get CurrencyMaster,Added CurrencySymbol in Select 
-- =============================================    
@EmploymentOATXNID INT =0     
,@CompanyID TINYINT=0    
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON;    
  SELECT RateIncreaseRequestID    
   ,RIR.EmploymentOATXNID    
   ,ContractorName    
   ,SupplierName    
   ,CurrentManager    
   ,CurrentRate    
   ,RequestedRate    
   ,RateIncreasePercentage    
   ,LastRateIncreaseDate=CONVERT(VARCHAR(15),LastRateIncreaseDate,101)     
   ,Comments    
   ,CreatedDate=CONVERT(VARCHAR(15),RIR.CreatedDate,101)     
   ,ModifiedDateByCandidate=CONVERT(VARCHAR(15),ModifiedDateByCandidate,101)     
   ,ApprovedOn=CONVERT(VARCHAR(15),ApprovedOn,101)     
   ,SendMailToAccountMgr    
   ,ApprovedBy    
   ,RateIncreaseStatus     
   ,UM.DisplayUserName    
   ,RIR.CompanyID  
   ,ISNULL(Cur.CurrencySymbol, '$') AS CurrencySymbol  
   FROM RateIncreaseRequest RIR WITH(NOLOCK)    
   LEFT JOIN UserMaster UM ON UM.UserID=RIR.ApprovedBy    

    LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) --ADDED BY CHAITALI TO GET CURRENCY SYMBOL
    ON EOAT.EmploymentOATXNID = RIR.EmploymentOATXNID  
    LEFT OUTER JOIN OfferAcceptedTXN OAT WITH (NOLOCK)  
    ON OAT.OfferAcceptedTXNID = EOAT.OfferAcceptedTXNID  
    LEFT OUTER JOIN MultipleSelection MS WITH (NOLOCK)  
    ON MS.MultipleSelectionID = OAT.MultipleSelectionID  
   LEFT OUTER JOIN Selection S WITH (NOLOCK)  
    ON S.SelectionID = MS.SelectionID  
   LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK)  
    ON RM.RequirementID = S.RequirementID  
    LEFT OUTER JOIN CurrencyMaster Cur WITH (NOLOCK)  
    ON RM.CountryID = Cur.CountryID  
    AND Cur.IsActive = 1 
   WHERE RIR.EmploymentOATXNID=@EmploymentOATXNID    
    AND RIR.CompanyID=@CompanyID    
    AND RIR.ModifiedDateByCandidate IS NOT NULL    
 END TRY    
    
 BEGIN CATCH    
  EXEC dbo.Usperrorhandling      
 END CATCH;    
END

GO

