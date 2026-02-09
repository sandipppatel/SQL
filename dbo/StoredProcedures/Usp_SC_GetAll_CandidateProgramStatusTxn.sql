CREATE PROCEDURE Usp_SC_GetAll_CandidateProgramStatusTxn  
-- =============================================  
-- Author:        Suchit Khunt  
-- Create date:   11.12.2025  
-- Description:   Add candidate program status  
-- EXEC Usp_SC_GetAll_CandidateProgramStatusTxn 1  
-- =============================================   
@CandidateID AS INT = 0   
AS  
BEGIN  
    SET NOCOUNT ON;   
    BEGIN TRY  
       
SELECT CPST.CandidateProgramStatusTxnID  
      ,CPST.CandidateProgramStatusMasterID  
      ,CPST.CandidateID  
      ,CPST.StatusDate  
      ,CPST.Comment  
      ,CPST.IsActive  
      ,CPST.CreatedDate  
      ,CPST.CreatedBy  
      ,CPST.UpdatedDate  
      ,CPST.UpdatedBy  
   ,CPSM.StatusName  
  FROM [dbo].[CandidateProgramStatusTxn] CPST WITH(NOLOCK)  
  INNER JOIN CandidateProgramStatusMaster CPSM  WITH(NOLOCK)  
 ON CPST.CandidateProgramStatusMasterID = CPSM.CandidateProgramStatusMasterID  
  WHERE CPST.CandidateID = @CandidateID AND CPST.IsActive = 1;  
     
  
    END TRY  
    BEGIN CATCH   
        EXEC uspErrorHandling;  
    END CATCH;  
  
    SET NOCOUNT OFF;  
END

GO

