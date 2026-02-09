CREATE PROCEDURE [usp_SC_Get_EmployeeBillRate]  
 -- =============================================  
 -- Author  : SHAILESH DESAI  
 -- Create date : 11-FEB-2025  
 -- Description : Candidate Effective BillRate for individual Employee  
 --Parameters : Exec [usp_SC_Get_EmployeeBillRate] @CandidateEffectiveBillRateID=1  
 -- =============================================  
   
 @EmploymentMasterID  INT = 0  
 ,@ClientID INT = 0  
 ,@QBTPayRollTypeID INT = 0  
 ,@CompanyID int =0 
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  SELECT   
    CEBR.EmploymentMasterID,      
    CEBR.EffectiveBillRate,  
    CEBR.EffectivePayRate,      
    CEBR.ClientID,  
    CEBR.EmploymentOATXNID      
  FROM CandidateEffectiveBillRate CEBR WITH(NOLOCK)      
  WHERE CEBR.EmploymentMasterID = @EmploymentMasterID  
  AND CEBR.ClientID = @ClientID  
  AND CEBR.QBTPayRollTypeID = @QBTPayRollTypeID  
  AND CEBR.CompanyID = @CompanyID
  ORDER BY CEBR.EmploymentMasterID  
  
  SET NOCOUNT OFF;  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

