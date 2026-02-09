CREATE PROCEDURE [Beta_usp_U_OnboardingCheckListClientMappingTxn_Status]  
-- =============================================  
-- Author:  Haresh Kyada  
-- Create date: 06/22/2021  
-- EXEC [Beta_usp_U_OnboardingCheckListClientMappingTxn_Status] 1,39  
--  Author :Shilpa Kulkarni   
 --  Update :  Added  Linked server script   
---  Date : 19/02/2024  
  
-- =============================================  
-- Add the parameters for the stored procedure here  
@CompanyID tinyint=1  
,@OnboardingCheckListClientMappingTxnID INT = 0  
AS  
     BEGIN           
        SET NOCOUNT ON;  
  BEGIN TRY  
    
    
   DECLARE @Status BIT=0  
   SELECT @Status=IsActive FROM OnboardingCheckListClientMappingTxn WITH(NOLOCK)   
    WHERE CompanyID=@CompanyID AND OnboardingCheckListClientMappingTxnID=@OnboardingCheckListClientMappingTxnID  
   IF(@Status=0)  
    BEGIN  
     UPDATE OnboardingCheckListClientMappingTxn SET IsActive=1 WHERE CompanyID=@CompanyID AND OnboardingCheckListClientMappingTxnID=@OnboardingCheckListClientMappingTxnID  
    END  
   ELSE  
    BEGIN  
     UPDATE OnboardingCheckListClientMappingTxn SET IsActive=0 WHERE CompanyID=@CompanyID AND OnboardingCheckListClientMappingTxnID=@OnboardingCheckListClientMappingTxnID  
    END  
   select @OnboardingCheckListClientMappingTxnID  
  
    ----------------------------  Client CheckList  Transaction to  insert update  in Linked Server   
   --  IF(@OnboardingCheckListClientMappingTxnID > 0)  
   --BEGIN  
   -- DECLARE @IsLinked BIT  
   --  ,@LinkedServerName NVARCHAR(100)    
   --  ,@DatabaseName NVARCHAR(100)  
   --  ,@TalentChannelID INT = 0  
   --  ,@query NVARCHAR(MAX)=''  
   --  ,@LinkID VarChar(36)   
   
   -- EXEC dbo.Usp_SC_LinkedServer_Existence    
   --  @TalentChannelID = @TalentChannelID,  
   --  @IsLinked = @IsLinked OUTPUT,    
   --  @LinkedServerName = @LinkedServerName OUTPUT,    
   --  @DatabaseName = @DatabaseName OUTPUT,    
   --  @StoredProcedureName = 'Beta_usp_LinkedServer_U_OnboardingCheckListClientMappingTxn_Status';   
       
   --  SELECT @LinkID = LinkID FROM OnboardingCheckListClientMappingTxn  WITH(NOLOCK)   
   --  WHERE OnboardingCheckListClientMappingTxnID=@OnboardingCheckListClientMappingTxnID  
      
   --  IF(@LinkID IS NULL)  
   --   BEGIN  
   --    SET @LinkID=NEWID()  
   --    UPDATE OnboardingCheckListClientMappingTxn SET LinkID = @LinkID  WHERE OnboardingCheckListClientMappingTxnID=@OnboardingCheckListClientMappingTxnID  
   --   END  
           
   -- IF(ISNULL(@IsLinked,0)=1)  
   --  BEGIN  
   --   SET @query = 'EXEC ['+@LinkedServerName+'].['+@DatabaseName+'].dbo.Beta_usp_LinkedServer_U_OnboardingCheckListClientMappingTxn_Status    
   --   @LinkID = ' + ISNULL('N''' + @LinkID + '''', 'NULL')   
                     
   --   --print @query  
   --   EXEC sp_executesql @query;  
   --  END  
   -- END   
        END TRY  
  BEGIN CATCH  
             EXEC uspErrorHandling;  
    select 0  
        END CATCH;  
        SET NOCOUNT OFF;  
     END;

GO

