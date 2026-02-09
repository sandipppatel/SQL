
CREATE PROCEDURE [dbo].[Beta_usp_GetAll_Employment_Rates]  
-- =============================================  
-- Author  : Haresh Kyada  
-- Create date : 02/24/2019  
-- Description : Get the Employee Rates Details  
--Parameters : Exec [Beta_usp_Get_Employment_Rates] @EmploymentOATXNID=1 
--SrNo. UpdatedDate           UpdatedBy            Description    
 --1.    26-march-2025      chaitali shinde        added all left join to get CurrencyMaster,Added CurrencySymbol in Select 
-- =============================================  
@EmploymentOATXNID INT = 0,  
@CompanyID TINYINT=0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
   SELECT  ER.EmploymentRateID  
    ,SetExmpt=CASE WHEN ER.IsExempt=1 THEN 'Yes' ELSE 'No' END  
    ,ER.ExemptBillRateFromClient  
    ,ER.ExemptPayRateToCandidate  
    ,ER.ExemptOverTimeRate  
    ,ER.PayRateTypeID  
    ,PT.PayRateTypeText  
    ,EffectiveStartDate=CONVERT(VARCHAR(15),ER.EffectiveStartDate,101)   
    ,EffectiveEndDate=CONVERT(VARCHAR(15),ER.EffectiveEndDate,101)  
    ,ER.EmploymentOATXNID  
	,ISNULL(Cur.CurrencySymbol, '$') AS CurrencySymbol  
   FROM EmploymentRate ER WITH(NOLOCK)   
   INNER JOIN PayRateTypeMaster PT WITH(NOLOCK)  
    ON PT.PayRateTypeID=ER.PayRateTypeID  
   LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK)  
    ON EOAT.EmploymentOATXNID = ER.EmploymentOATXNID  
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
   WHERE ER.EmploymentOATXNID=@EmploymentOATXNID   
    AND ER.CompanyID=@CompanyID  
  
  OPTION (RECOMPILE);  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

