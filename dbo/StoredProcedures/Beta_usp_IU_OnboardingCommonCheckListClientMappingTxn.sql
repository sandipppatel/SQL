CREATE PROCEDURE [Beta_usp_IU_OnboardingCommonCheckListClientMappingTxn]  
  
-- =============================================  
-- Author:  Sweta Rana  
-- Create date: 26 July 2022  
-- Description: To insert or update mapping of Common checklist to client  
  
--  Author :Shilpa Kulkarni   
 --  Update :  Added  Linked server script   
---  Date : 19/02/2024  
-- =============================================  
-- Add the parameters for the stored procedure here  
@OnboardingCommonChecklistMappingTxnID INT= 0  
,@ClientID  INT= 0  
,@OnboardingCheckListMasterID INT= 0  
,@CreatedByOrModifiedBy INT= 0  
,@CompanyID TINYINT=0  
AS  
     BEGIN  
         SET NOCOUNT ON;  
         BEGIN TRY  
    
             IF NOT EXISTS(SELECT 1 FROM OnboardingCommonChecklistMappingTxn WITH(NOLOCK)   
    WHERE ClientID=@ClientID   
     )  
     BEGIN  
      INSERT INTO [dbo].[OnboardingCommonChecklistMappingTxn]  
        (ClientID  
        ,OnboardingCheckListMasterID  
        ,CreatedOrModifiedDate  
        ,CreatedOrModifiedBy  
        ,CompanyID  
        ,LinkID)  
                             VALUES  
                             (@ClientID,  
                              @OnboardingCheckListMasterID,  
          GETDATE(),  
                              @CreatedByOrModifiedBy,  
         @CompanyID,   
         NEWID()  
                             );    
       SET @OnboardingCommonChecklistMappingTxnID = IDENT_CURRENT('OnboardingCommonChecklistMappingTxn')                             
     END                      
    ELSE  
     UPDATE OnboardingCommonChecklistMappingTxn set   
     OnboardingCheckListMasterID=@OnboardingCheckListMasterID,  
     CreatedOrModifiedDate=GETDATE(),  
     CreatedOrModifiedBy=@CreatedByOrModifiedBy  
     where ClientID=@ClientID  
       
   SELECT @OnboardingCommonChecklistMappingTxnID  
  
   ----------------------------  Client CheckList  Transaction to  insert update  in Linked Server   
 --If(@OnboardingCommonChecklistMappingTxnID >0)  
 --  BEGIN  
 --   DECLARE @IsLinked BIT  
 --    ,@LinkedServerName NVARCHAR(100)    
 --    ,@DatabaseName NVARCHAR(100)  
 --    ,@TalentChannelID INT = 0  
 --    ,@query NVARCHAR(MAX)=''  
 --    ,@LinkID NVARCHAR(36)= Null  
 --    ,@OnboardingCheckListName VARCHAR (100) = NULL  
   
 --   EXEC dbo.Usp_SC_LinkedServer_Existence    
 --    @TalentChannelID = @TalentChannelID,  
 --    @IsLinked = @IsLinked OUTPUT,    
 --    @LinkedServerName = @LinkedServerName OUTPUT,    
 --    @DatabaseName = @DatabaseName OUTPUT,    
 --    @StoredProcedureName = 'Beta_usp_LinkedServer_IU_OnboardingCommonCheckListClientMappingTxn';   
  
 --    SET @LinkID = (SELECT LinkID FROM OnboardingCommonChecklistMappingTxn  WITH(NOLOCK) WHERE OnboardingCommonChecklistMappingTxnID=@OnboardingCommonChecklistMappingTxnID)           
 --    IF(@LinkID IS NULL)  
 --     BEGIN  
 --      SET @LinkID=NEWID()  
 --      UPDATE OnboardingCommonChecklistMappingTxn SET LinkID = @LinkID  WHERE OnboardingCommonChecklistMappingTxnID=@OnboardingCommonChecklistMappingTxnID  
 --     END  
  
 --    Declare @LinkIDForClient VARCHAR(36)=NULL  
 --    SELECT @LinkIDForClient = LinkID FROM ClientMaster  WITH(NOLOCK) WHERE ClientID=@ClientID  
 --    SELECT @OnboardingCheckListName=OnboardingCheckListName FROM OnboardingCheckListMaster WITH(NOLOCK) WHERE OnboardingCheckListMasterID=@OnboardingCheckListMasterID  
        
 --    IF(ISNULL(@IsLinked,0)=1)     
 --     BEGIN  
 --      SET @query = 'EXEC ['+@LinkedServerName+'].['+@DatabaseName+'].dbo.Beta_usp_LinkedServer_IU_OnboardingCommonCheckListClientMappingTxn     
 --              @OnboardingCheckListName = ' + ISNULL(N'''' + @OnboardingCheckListName + N'''', N'NULL') + ',  
 --        @LinkID = ' + ISNULL('N''' + @LinkID + '''', 'NULL') + ',  
 --        @LinkIDForClient = ' + ISNULL('N''' + @LinkIDForClient + '''', 'NULL')  
          
 --      EXEC sp_executesql @query;  
 --    END  
 --   END   
    
         END TRY  
         BEGIN CATCH  
             EXEC uspErrorHandling;  
             SELECT 0;  
         END CATCH;  
         SET NOCOUNT OFF;  
     END;

GO

