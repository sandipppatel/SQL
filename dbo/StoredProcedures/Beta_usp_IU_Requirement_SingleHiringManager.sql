--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- 
CREATE PROCEDURE [Beta_usp_IU_Requirement_SingleHiringManager]   
/*  
 -- Author :HARESH KYADA   
-- Create date : 09/13/2017  
  
 Description : Requirement Hirring Manager dtl...  
  Parameters : EXEC  [dbo].[Usp_IU_Requirement_SingleHiringManager]  
       @RequirementID  = 115225 ,  
       @HiringManagerID =  NULL   
*/  
(@RequirementID INT = 0,  
@HiringManagerID INT=0  
,@CompanyID TINYINT=NULL)  
AS  
  
BEGIN  
  BEGIN TRY  
    SET NOCOUNT ON  
  IF (@HiringManagerID <> 0 AND @RequirementID<>0)  
   BEGIN  
    IF NOT EXISTS  
    (  
     SELECT 1  
     FROM RequirementHiringManagerTxn  WITH(NOLOCK)  
     WHERE ClientHiringManagerID = @HiringManagerID  
     AND RequirementID = @RequirementID  
    )  
    BEGIN  
     INSERT INTO RequirementHiringManagerTxn(ClientHiringManagerID,RequirementID,CompanyID)  
      SELECT @HiringManagerID,@RequirementID,@CompanyID  
    END  
   END  
    SELECT 1 AS SUCCESS  
  END TRY  
  BEGIN CATCH  
  EXEC uspErrorHandling  
  END CATCH;  
END

GO

