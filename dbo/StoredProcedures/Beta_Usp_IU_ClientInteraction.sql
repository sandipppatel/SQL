CREATE PROCEDURE [Beta_Usp_IU_ClientInteraction]  
 -- =============================================  
 -- Author: Shailesh Desai  
 -- Create date : 08-Oct-2018  
 -- Description : Insert or update Client Interaction for individRual   
 /*Parameters : Exec [Beta_Usp_IU_ClientInteraction]   
  
 -- Hrishikesh Nangare  
 -- Update :  Added  Linked server script   
 -- Date : 16/02/2024  
*/  
 -- =============================================  
 @ClientInteractionID INT = 0  
 ,@FileDocument VARBINARY(MAX)=NULL  
 ,@FileType VARCHAR(255) = NULL  
 ,@FileExtension VARCHAR(10) = NULL  
 ,@FileName VARCHAR(300) = NULL   
 ,@Description VARCHAR(255) = NULL  
 ,@ClientID INT = 0  
 ,@IsFileUpdate BIT=0   
 ,@CreatedOrModifiedBy INT = 0  
 ,@CompanyID TINYINT=NULL  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  DECLARE @ID INT  
  
  IF (@ClientInteractionID=0 OR  
     NOT EXISTS (  
      SELECT 1  
      FROM ClientInteraction WITH (NOLOCK)  
      WHERE ClientInteractionID = @ClientInteractionID  
      )  
     )  
   BEGIN  
    INSERT INTO [dbo].ClientInteraction (  
     FileDocument  
     ,FileType  
     ,FileExtension  
     ,FileName  
     ,Description  
     ,ClientID  
     ,CreatedBy  
     ,CreatedDate  
     ,CompanyID  
     )  
    VALUES (  
     @FileDocument  
     ,RTRIM(LTRIM(@FileType))  
     ,RTRIM(LTRIM(@FileExtension))  
     ,RTRIM(LTRIM(@FileName))  
     ,RTRIM(LTRIM(@Description))  
     ,@ClientID  
     ,@CreatedOrModifiedBy  
     ,GETDATE()  
     ,@CompanyID  
     )  
  
    SET @ID = IDENT_CURRENT('ClientInteraction')  
   END  
  ELSE  
   BEGIN  
    IF @IsFileUpdate=1   
     BEGIN  
      UPDATE [dbo].ClientInteraction  
      SET FileDocument = @FileDocument  
       ,FileType = RTRIM(LTRIM(@FileType))  
       ,FileExtension = RTRIM(LTRIM(@FileExtension))  
       ,FileName = RTRIM(LTRIM(@FileName))         
       ,Description = RTRIM(LTRIM(@Description))  
       ,ClientID = @ClientID  
       ,ModifiedBy = @CreatedOrModifiedBy  
       ,ModifiedDate = GETDATE()  
       ,CompanyID=@CompanyID  
      WHERE ClientInteractionID = @ClientInteractionID  
     END  
    ELSE  
     BEGIN  
      UPDATE [dbo].ClientInteraction  
      SET Description = @Description  
       ,ClientID = @ClientID  
       ,ModifiedBy = @CreatedOrModifiedBy  
       ,ModifiedDate = GETDATE()  
       ,CompanyID=@CompanyID  
      WHERE ClientInteractionID = @ClientInteractionID  
     END  
  
    SET @ID = @ClientInteractionID  
   END  
    
  SELECT @ID  
  
  --======================================================================================  
  -- Move data to HealthWorks Database From SourcePros  
  --======================================================================================  
  
  --IF(@ClientID>0)  
  -- BEGIN  
  --  DECLARE @IsLinked BIT  
  --   ,@LinkedServerName NVARCHAR(100)    
  --   ,@DatabaseName NVARCHAR(100)  
  --   ,@TalentChannelID INT = 0  
  --   ,@query NVARCHAR(MAX)=''       
   
  --  EXEC dbo.Usp_SC_LinkedServer_Existence    
  --   @TalentChannelID = @TalentChannelID,  
  --   @IsLinked = @IsLinked OUTPUT,    
  --   @LinkedServerName = @LinkedServerName OUTPUT,    
  --   @DatabaseName = @DatabaseName OUTPUT,    
  --   @StoredProcedureName = NULL;   
  
  --  DECLARE @LinkID VARCHAR(36)  
  --   ,@DynamicSQL NVARCHAR(MAX)  
  --   ,@RecordCheckQuery NVARCHAR(MAX)=null  
      
  --  SELECT @LinkID = LinkID FROM ClientInteraction WITH(NOLOCK) WHERE ClientInteractionID=@ID  
  
  --  IF(@LinkID IS NULL)  
  --   BEGIN  
  --    SET @LinkID=NEWID()  
  --    UPDATE ClientInteraction SET LinkID = @LinkID  WHERE ClientInteractionID=@ID  
  --   END  
  
  --  DECLARE @ClientLinkID VARCHAR(36)  
          
  --  SELECT @FileDocument=ci.FileDocument  
  --   ,@FileType=ci.FileType  
  --   ,@FileExtension=ci.FileExtension  
  --   ,@FileName=ci.FileName  
  --   ,@Description=ci.Description    
  --   ,@ClientLinkID=cm.LinkID  
  --   FROM ClientInteraction ci WITH(NOLOCK)   
  --   INNER JOIN ClientMaster cm WITH(NOLOCK)  
  --    ON CM.ClientID=ci.ClientID  
  --    WHERE  ci.LINKID = @LinkID  
          
  --  DECLARE @RecordCount INT  
          
  --  SET @RecordCheckQuery =   
  --   'SELECT @ClientID=ClientID  ' +  
  --   'FROM [' + @LinkedServerName + '].['+@DatabaseName+'].[dbo].ClientMaster '+  
  --   'WHERE LinkID= @ClientLinkID'  
              
  --  EXEC sp_executesql @RecordCheckQuery, N'@ClientID INT output, @ClientLinkID VARCHAR(36)', @ClientID OUTPUT,  @ClientLinkID   
          
  --  SELECT @ClientID AS ClientID  
  
  --  SET @RecordCheckQuery =   
  --   'SELECT @RecordCount=COUNT(1)  ' +  
  --   'FROM [' + @LinkedServerName + '].['+@DatabaseName+'].[dbo].ClientInteraction '+  
  --   'WHERE LinkID= @LinkID'  
              
  --  EXEC sp_executesql @RecordCheckQuery, N'@RecordCount INT output, @LinkID VARCHAR(36)', @RecordCount OUTPUT,  @LinkID        
         
  --  SELECT @RecordCount  
  
  --  IF(@RecordCount=1)  
  --   BEGIN  
  --    SET @DynamicSQL = '  
  --     UPDATE [' + @LinkedServerName + '].['+@DatabaseName+'].[dbo].ClientInteraction  
  --     SET FileDocument=@FileDocument  
  --      ,FileType=@FileType  
  --      ,FileExtension=@FileExtension  
  --      ,FileName=@FileName  
  --      ,Description=@Description  
  --     WHERE LinkID=@LinkID'  
  
  --    PRINT @DynamicSQL  
  
  --    -- Execute the dynamic SQL  
  --    EXEC sp_executesql @DynamicSQL, N'@FileDocument VARBINARY(MAX), @FileType VARCHAR(300), @FileExtension VARCHAR(10), @FileName VARCHAR(255), @Description VARCHAR(255), @LinkID VARCHAR(36)'  
  --    , @FileDocument, @FileType, @FileExtension,@FileName,@Description,@LinkID  
  --   END  
  --  ELSE  
  --   BEGIN  
  --    DECLARE @CompanyIDEH int=1  
  --    SET @DynamicSQL = '  
  --     INSERT INTO [' + @LinkedServerName + '].[' + @DatabaseName + '].[dbo].ClientInteraction  
  --      (FileDocument, FileType, FileExtension, FileName, Description, LinkID,CompanyID,ClientID)  
  --     VALUES  
  --      (@FileDocument, @FileType, @FileExtension, @FileName, @Description, @LinkID, @CompanyIDEH, @ClientID)'  
  --    PRINT @DynamicSQL  
  
  --    -- Execute the dynamic SQL  
  --    EXEC sp_executesql @DynamicSQL, N'@FileDocument VARBINARY(MAX), @FileType VARCHAR(300), @FileExtension VARCHAR(10), @FileName VARCHAR(255), @Description VARCHAR(255), @LinkID VARCHAR(36), @CompanyIDEH INT, @ClientID INT'  
  --    , @FileDocument, @FileType, @FileExtension, @FileName, @Description, @LinkID,@CompanyIDEH,@ClientID  
  --   END  
  -- END   
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

