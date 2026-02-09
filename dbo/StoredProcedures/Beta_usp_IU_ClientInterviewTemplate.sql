CREATE PROCEDURE [Beta_usp_IU_ClientInterviewTemplate]  
 -- =============================================  
 -- Author: HARESH KYADA  
 -- Create date : 05/14/2021  
 -- Description : Insert or update ClientInterviewTemplate for individual   
 -- =============================================  
@ClientInterviewTemplateID INT=0  
,@ClientID INT=0  
,@InterviewTitleText VARCHAR(250)=NULL  
,@InterviewTemplateText VARCHAR(MAX)=NULL  
,@IsActive BIT=0  
,@IsDefault BIT=0  
,@CreatedByOrModifiedBy INT=0  
,@CompanyID TINYINT=0  
,@TemplateType INT=0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  DECLARE @ID INT  
  
  IF (@ClientID <> 0 AND @ClientID IS NOT NULL)  
   BEGIN  
    IF(@IsDefault=1)  
     BEGIN  
      update ClientInterviewTemplate SET IsDefault=0 WHERE ClientID=@ClientID AND TemplateType=@TemplateType  
     END  
    IF (@ClientInterviewTemplateID=0)  
     BEGIN  
      INSERT INTO [dbo].ClientInterviewTemplate (ClientID  
       ,InterviewTemplateText  
       ,InterviewTitleText  
       ,IsActive  
       ,CreatedDate  
       ,CreatedBy  
       ,ModifiedDate  
       ,ModifiedBy  
       ,CompanyID  
       ,IsDefault  
       ,TemplateType)  
      VALUES (@ClientID  
       ,@InterviewTemplateText  
       ,@InterviewTitleText  
       ,@IsActive  
       ,GETDATE()  
       ,@CreatedByOrModifiedBy  
       ,NULL  
       ,NULL  
       ,@CompanyID  
       ,@IsDefault  
       ,@TemplateType)  
  
      SET @ID=  IDENT_CURRENT('ClientInterviewTemplate')        
     END      
    ELSE  
     BEGIN  
      UPDATE ClientInterviewTemplate  
       SET  InterviewTemplateText=@InterviewTemplateText  
       ,InterviewTitleText=@InterviewTitleText  
       ,IsActive=@IsActive  
       ,IsDefault=@IsDefault  
       ,ModifiedDate=GETDATE()  
       ,ModifiedBy=@CreatedByOrModifiedBy   
       ,TemplateType=@TemplateType  
      WHERE  ClientInterviewTemplateID=@ClientInterviewTemplateID  
      SET @ID=@ClientInterviewTemplateID  
     END  
   END  
  SELECT @ID  
  
  --======================================================================================  
  --Move data to HealthWorks Database From SourcePros  
  --======================================================================================  
  --IF(@ID>0)  
  -- BEGIN  
  --  DECLARE @IsLinked BIT  
  --   ,@LinkedServerName NVARCHAR(100)    
  --   ,@DatabaseName NVARCHAR(100)  
  --   ,@TalentChannelID INT = 0  
  --   ,@query NVARCHAR(MAX)=''  
  --   ,@LinkID VARCHAR(36)=NULL  
  --   ,@ClientLinkID VARCHAR(36)=NULL  
  
  --  EXEC dbo.Usp_SC_LinkedServer_Existence    
  --   @TalentChannelID = @TalentChannelID,  
  --   @IsLinked = @IsLinked OUTPUT,    
  --   @LinkedServerName = @LinkedServerName OUTPUT,    
  --   @DatabaseName = @DatabaseName OUTPUT,    
  --   @StoredProcedureName = 'Beta_usp_LinkedServer_IU_ClientInterviewTemplate';   
      
  --  IF(ISNULL(@IsLinked,0)=1)  
  --   BEGIN  
  --    SELECT @LinkID=LinkID FROM ClientInterviewTemplate CM WITH(NOLOCK) WHERE ClientInterviewTemplateID=@ID  
  --    SELECT @ClientLinkID=LinkID FROM ClientMaster CM WITH(NOLOCK) WHERE ClientID=@ClientID  
  
  --    --GUID update for client if not exists  
  --    IF(@LinkID IS NULL)  
  --     BEGIN  
  --      SET @LinkID=NEWID()  
  --      UPDATE ClientInterviewTemplate SET LinkID=@LinkID WHERE ClientInterviewTemplateID=@ID  
  --     END  
        
  
  --    SET @query = 'EXEC ['+@LinkedServerName+'].['+@DatabaseName+'].dbo.Beta_usp_LinkedServer_IU_ClientInterviewTemplate     
  --     @LinkID= ' + ISNULL('N''' + @LinkID + '''', 'NULL')+',  
  --     @ClientLinkID= ' + ISNULL('N''' + @ClientLinkID + '''', 'NULL')+',  
  --     @InterviewTemplateText= ' + ISNULL('N''' + @InterviewTemplateText + '''', 'NULL')+',  
  --     @IsActive= ' + ISNULL('N''' + CAST(@IsActive AS VARCHAR(20)) + '''', 'NULL')+',  
  --     @IsDefault= ' + ISNULL('N''' + CAST(@IsDefault AS VARCHAR(20)) + '''', 'NULL')+',  
  --     @TemplateType= ' + ISNULL('N''' + CAST(@TemplateType AS VARCHAR(20)) + '''', 'NULL')  
         
         
  --    Print @query            
  --    EXEC sp_executesql @query;        
  --   END  
  -- END  
  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

