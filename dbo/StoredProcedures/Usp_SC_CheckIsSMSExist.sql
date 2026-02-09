CREATE PROCEDURE [Usp_SC_CheckIsSMSExist]          
-- =============================================          
-- Author  : Vishakha Thorave         
-- Create date : 08-11-2025         
-- Description : Get SMS Text Actionwise.          
-- Parameters : Exec [Usp_SC_CheckIsSMSExist] 1,136127,0,0,0     
--Exec [Usp_SC_CheckIsSMSExist] null,1 ,1282873,129857,0    
    
-- =============================================                  
@CompanyID INT = 0,  
@SmsID int = null,   
@CandidateID int = 0,     
@RequirementID int = 0,    
@ActionID int = 0       
AS          
BEGIN          
 BEGIN TRY          
 SET NOCOUNT ON;          
          
   DECLARE @CID INT;      
    DECLARE @RID INT;      
    DECLARE @SMSBody VARCHAR(max);      
    DECLARE @Result int;      
      
  IF @SmsID <> 0    
 BEGIN    
  SELECT @CID = CandidateID,      
      @RID = RequirementID,      
      @SMSBody = SMSBody      
  FROM SMSMaster      
  WHERE SMSID = @SMSID AND CompanyID = @CompanyID;      
      
  IF EXISTS (      
   SELECT 1      
   FROM SMSMaster       
   WHERE SMSID = @SMSID       
     AND CompanyID = @CompanyID       
     AND CandidateID = @CID      
     AND RequirementID = @RID      
     AND SMSBody = @SMSBody      
  )      
  BEGIN      
   SET @Result = 1;  -- Data already exists      
  END      
  ELSE      
  BEGIN      
   SET @Result = 0;  -- Data does not exist      
  END      
 END    
 ELSE    
 BEGIN    
    
 IF EXISTS (      
   SELECT top 1 1      
   FROM SMSMaster       
   WHERE CompanyID = @CompanyID       
     AND CandidateID = @CandidateID      
     AND RequirementID = @RequirementID      
     AND ActionID = @ActionID      
  )      
  BEGIN      
   SET @Result = 1;  -- Data already exists      
  END      
  ELSE      
  BEGIN      
   SET @Result = 0;  -- Data does not exist      
  END      
 END    
    
      
     
  SELECT @Result as ID;    
              
  SET NOCOUNT OFF;          
 END TRY                 
    BEGIN CATCH          
    EXEC dbo.uspErrorHandling           
  END CATCH;          
END

GO

