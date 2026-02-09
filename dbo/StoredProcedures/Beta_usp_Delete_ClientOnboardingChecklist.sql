CREATE PROCEDURE [Beta_usp_Delete_ClientOnboardingChecklist]  
-- =============================================  
-- Author:  Haresh Kyada  
-- Create date: 06/22/2021  
-- EXEC [Beta_usp_Delete_ClientOnboardingChecklist] 1, 5  
  
 --  Author :Shilpa Kulkarni   
 --  Update :  Added  Linked server script   
 --  Date : 21/02/2024  
-- =============================================  
-- Add the parameters for the stored procedure here  
@CompanyID tinyint=0  
,@OnboardingCheckListClientMappingTxnID INT = 0  
  
AS  
     BEGIN           
        SET NOCOUNT ON;  
        BEGIN TRY  
  Declare @LinkID VARCHAR(36)= NULL  
  
  SET @LinkID  =(Select LinkID FROM OnboardingCheckListClientMappingTxn WITH (NOLOCK)  
              WHERE OnboardingCheckListClientMappingTxnID= @OnboardingCheckListClientMappingTxnID  
     AND CompanyID=@CompanyID )  
     
  
  Select * FROM OnboardingCheckListClientMappingTxn WITH (NOLOCK)  
              WHERE OnboardingCheckListClientMappingTxnID= @OnboardingCheckListClientMappingTxnID  
     AND CompanyID=@CompanyID   
       
     ----------------------------  Client Contact  Transaction to  delete  in Linked Server   
   
     
   --DECLARE @IsLinked BIT  
   -- ,@LinkedServerName NVARCHAR(100)    
   -- ,@DatabaseName NVARCHAR(100)  
   -- ,@TalentChannelID INT = 0  
   -- ,@query NVARCHAR(MAX)=''  
       
   --EXEC dbo.Usp_SC_LinkedServer_Existence    
   -- @TalentChannelID = @TalentChannelID,  
   -- @IsLinked = @IsLinked OUTPUT,    
   -- @LinkedServerName = @LinkedServerName OUTPUT,    
   -- @DatabaseName = @DatabaseName OUTPUT,    
   -- @StoredProcedureName = 'Beta_usp_LinkedServer_Delete_ClientOnboardingChecklist';   
          
      
   --IF ISNULL(@IsLinked, 0) = 1  
   -- BEGIN  
   --  SET @query =  'EXEC [' + @LinkedServerName + '].' + @DatabaseName + '.dbo.Beta_usp_LinkedServer_Delete_ClientOnboardingChecklist  
   --   @LinkID = ' + ISNULL('N''' + @LinkID + '''', 'NULL')   
       
   --  --  PRINT @query;  
   --  EXEC sp_executesql @query;  
   -- END;     
         END TRY  
         BEGIN CATCH  
             EXEC uspErrorHandling;  
         END CATCH;  
         SET NOCOUNT OFF;  
     END;

GO

