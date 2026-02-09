CREATE PROCEDURE [Beta_Usp_IU_ClientResumeTemplateDocument]  
 -- =============================================  
 -- Author: Sweta Rana  
 -- Create date : 2-10-2020  
 -- Description : Insert or update Client Resume Template for individual   
 /*Parameters : Exec [ClientResumeTemplateDocument]   
*/  
 -- =============================================  
 @ClientResumeTemplateID INT = 0  
 ,@FileDocument VARBINARY(MAX)=NULL  
 ,@FileType VARCHAR(255) = NULL  
 ,@FileExtension VARCHAR(10) = NULL  
 ,@FileName VARCHAR(300) = NULL   
 ,@IsActive BIT = NULL  
 ,@ClientID INT = 0  
 ,@IsFileUpdate BIT=0  
 ,@Highlight VARCHAR(255) = NULL  
 ,@CreatedOrModifiedBy INT = 0  
 ,@CompanyID tinyint = 0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  DECLARE @ID INT  
  IF (@ClientResumeTemplateID = 0)  
   BEGIN  
    INSERT INTO [dbo].ClientResumeTemplateDocument (  
     FileDocument  
     ,FileType  
     ,FileExtension  
     ,FileName  
     ,ClientID  
     ,CreatedBy  
     ,CreatedDate  
     ,IsActive  
     ,CompanyID  
     )  
    VALUES (  
     @FileDocument  
     ,RTRIM(LTRIM(@FileType))  
     ,RTRIM(LTRIM(@FileExtension))  
     ,RTRIM(LTRIM(@FileName))  
     ,@ClientID  
     ,@CreatedOrModifiedBy  
     ,GETDATE()  
     ,@IsActive  
     ,@CompanyID  
     )  
  
    SET @ID = IDENT_CURRENT('ClientResumeTemplateDocument')  
    IF @IsActive=1  
    BEGIN  
        UPDATE [dbo].ClientResumeTemplateDocument  
        SET IsActive=0  
        WHERE ClientResumeTemplateID <> @ID  
      AND CompanyID=@CompanyID  
      AND ClientID=@ClientID  
    END  
   END  
  ELSE  
   BEGIN  
    IF @IsFileUpdate=1   
     BEGIN  
      UPDATE [dbo].ClientResumeTemplateDocument  
      SET FileDocument = @FileDocument  
       ,FileType = RTRIM(LTRIM(@FileType))  
       ,FileExtension = RTRIM(LTRIM(@FileExtension))  
       ,FileName = RTRIM(LTRIM(@FileName))            
       ,ModifiedBy = @CreatedOrModifiedBy  
       ,ModifiedDate = GETDATE()  
       ,IsActive=@IsActive  
      WHERE ClientResumeTemplateID = @ClientResumeTemplateID  
      AND CompanyID=@CompanyID  
      AND ClientID=@ClientID  
     END  
    ELSE  
        BEGIN  
        UPDATE [dbo].ClientResumeTemplateDocument  
        SET IsActive=@IsActive  
        WHERE ClientResumeTemplateID = @ClientResumeTemplateID  
      AND CompanyID=@CompanyID  
      AND ClientID=@ClientID  
        END  
    IF @IsActive=1  
    BEGIN  
        UPDATE [dbo].ClientResumeTemplateDocument  
        SET IsActive=0  
        WHERE ClientResumeTemplateID <> @ClientResumeTemplateID  
      AND CompanyID=@CompanyID  
      AND ClientID=@ClientID  
    END  
      
    SET @ID = @ClientResumeTemplateID  
   END  
    
  
  SELECT @ID  
--  IF(@ID>0)  
--   BEGIN  
--    --Move record to Healthwork Check only LinkServer Here--  
--    DECLARE @IsLinked BIT  
--     ,@LinkedServerName NVARCHAR(100)    
--     ,@DatabaseName NVARCHAR(100)  
--     ,@TalentChannelID INT = 0  
--     ,@query NVARCHAR(MAX)=''          
--     ,@DynamicSQL NVARCHAR(MAX)=''  
  
--    EXEC dbo.Usp_SC_LinkedServer_Existence    
--     @TalentChannelID = @TalentChannelID,  
--     @IsLinked = @IsLinked OUTPUT,    
--     @LinkedServerName = @LinkedServerName OUTPUT,    
--     @DatabaseName = @DatabaseName OUTPUT,    
--     @StoredProcedureName = NULL;  
      
--    IF(ISNULL(@IsLinked,0)=1)  
--     BEGIN  
--      DECLARE @LinkID VARCHAR(36)  
--       ,@ClientLinkID varchar(36)  
--       ,@EHClientID INT=0  
--       ,@RecordCount  INT  
--       ,@RecordCheckQuery NVARCHAR(MAX)  
         
  
--       SELECT @LinkID=CD.LinkID  
--        ,@ClientLinkID=cm.LinkID  
--       FROM ClientResumeTemplateDocument cd with(nolock)   
--        inner join Clientmaster CM with(nolock)  
--         ON CM.ClientID=cd.ClientID  
--         WHERE  cd.ClientResumeTemplateID = @ID  
         
--       IF(@LinkID IS NULL)  
--        BEGIN  
--         SET @LinkID=NEWID()  
--         UPDATE ClientResumeTemplateDocument SET LinkID=@LinkID WHERE  ClientResumeTemplateID = @ID  
--        END  
  
--       SET @RecordCheckQuery =   
--         'SELECT @EHClientID=ClientID  ' +  
--         'FROM [' + @LinkedServerName + '].['+@DatabaseName+'].[dbo].ClientMaster '+  
--         'WHERE LinkID= @ClientLinkID'  
                     
--       print @RecordCheckQuery    
         
--       EXEC sp_executesql @RecordCheckQuery, N'@EHClientID INT output, @ClientLinkID VARCHAR(36)', @EHClientID output,  @ClientLinkID   
  
  
--       SET @RecordCheckQuery =   
--         'SELECT @RecordCount=COUNT(1)  ' +  
--         'FROM [' + @LinkedServerName + '].['+@DatabaseName+'].[dbo].ClientResumeTemplateDocument '+  
--         'WHERE LinkID= @LinkID'  
  
                     
--       print @RecordCheckQuery  
             
--       EXEC sp_executesql @RecordCheckQuery, N'@RecordCount INT output, @LinkID VARCHAR(36)', @RecordCount output,  @LinkID        
--       --if record exist then update  
--       IF(@RecordCount=1)  
--        BEGIN  
--         IF @IsFileUpdate=1   
--          BEGIN  
--           SET @DynamicSQL = '  
--            UPDATE [' + @LinkedServerName + '].['+@DatabaseName+'].[dbo].ClientResumeTemplateDocument  
--            SET FileDocument = @FileDocument  
--            ,FileType = RTRIM(LTRIM(@FileType))  
--            ,FileExtension = RTRIM(LTRIM(@FileExtension))  
--            ,FileName = RTRIM(LTRIM(@FileName))         
--            ,ModifiedBy = 1  
--            ,ModifiedDate = GETDATE()  
--            ,IsActive=@IsActive  
--            WHERE LinkID=@LinkID'  
--           print @DynamicSQL  
--           -- Execute the dynamic SQL  
--           EXEC sp_executesql @DynamicSQL, N'@FileDocument VARBINARY(MAX), @FileType VARCHAR(300), @FileExtension VARCHAR(10), @FileName VARCHAR(300),@IsActive BIT,@LinkID VARCHAR(36)', @FileDocument, @FileType, @FileExtension,@FileName,@IsActive,@LinkID 
 
--          END  
--         ELSE  
--          BEGIN  
--           SET @DynamicSQL = '  
--            UPDATE [' + @LinkedServerName + '].['+@DatabaseName+'].[dbo].ClientResumeTemplateDocument  
--            SET IsActive=@IsActive  
--            WHERE LinkID=@LinkID'  
  
--           print @DynamicSQL  
--           EXEC sp_executesql @DynamicSQL, N'@IsActive BIT,@LinkID VARCHAR(36)', @IsActive,@LinkID  
--          END  
--         END  
--       ELSE  
--        BEGIN  
--         SET @DynamicSQL = '  
--          INSERT INTO [' + @LinkedServerName + '].[' + @DatabaseName + '].[dbo].ClientResumeTemplateDocument  
--           (FileDocument, FileType, FileExtension, FileName, ClientID, CreatedBy, CreatedDate, IsActive, LinkID,CompanyID)  
--          VALUES  
--           (@FileDocument, RTRIM(LTRIM(@FileType)), RTRIM(LTRIM(@FileExtension)), RTRIM(LTRIM(@FileName)),  @EHClientID, 1, GETDATE(), @IsActive, @LinkID,1)'  
  
--         -- Print the dynamic SQL  
--         PRINT @DynamicSQL  
  
--         -- Execute the dynamic SQL  
--         EXEC sp_executesql @DynamicSQL, N'@FileDocument VARBINARY(MAX), @FileType VARCHAR(300), @FileExtension VARCHAR(10), @FileName VARCHAR(300),  @EHClientID INT, @IsActive BIT, @LinkID VARCHAR(36)', @FileDocument, @FileType, @FileExtension, @FileName
--, @EHClientID, @IsActive, @LinkID  
  
--        END  
--     END  
--   END  
  
  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

