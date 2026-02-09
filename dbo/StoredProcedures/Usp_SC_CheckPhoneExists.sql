CREATE PROCEDURE [Usp_SC_CheckPhoneExists]  
-- =============================================  
-- Author:  Suchit Khunt  
-- Create date: 2024-12-24  
-- Description: Check phone exist or not  
-- EXEC Usp_SC_CheckPhoneExists '2174564564'   
-- =============================================  
@Phone VARCHAR(20) = NULL  
AS  
BEGIN   
 SET NOCOUNT ON;  
  
IF NOT EXISTS (     SELECT 1     FROM CandidateMaster WITH (NOLOCK)     WHERE Mobile IS NOT NULL     AND REPLACE(REPLACE(REPLACE(Mobile, '(', ''), ')', ''), '-', '') = @Phone )  
 BEGIN  
  SELECT  
   0;  
 END;  
 ELSE  
 BEGIN  
  SELECT  
   2;  
 END;  
END;

GO

