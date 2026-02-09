CREATE PROCEDURE [Beta_usp_IU_ClientDocument]  
 -- =============================================  
 -- Author: HARESH KYADA  
 -- Create date : 09/12/2017  
 -- Description : Insert or update ClientDocument for individual   
 /*Parameters : Exec [Usp_IU_ClientDocument]   
  
 --  Hrishikesh Nangare  
 --  Update :  Added  Linked server script   
 -   Date : 15/02/2024  
*/  
 -- =============================================  
 @ClientDocumentID INT = 0  
 ,@FileDocument VARBINARY(MAX)=NULL  
 ,@FileType VARCHAR(255) = NULL  
 ,@FileExtension VARCHAR(10) = NULL  
 ,@FileName VARCHAR(300) = NULL  
 ,@DocumentType INT = 0  
 ,@ContractTypeID INT = 0  
 ,@Description VARCHAR(255) = NULL  
 ,@ClientID INT = 0  
 ,@IsFileUpdate BIT=0  
 ,@CompanyID TINYINT=NULL  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  PRINT @IsFileUpdate  
  
  DECLARE @ID INT  
  
  IF (@ClientDocumentID=0 OR  
     NOT EXISTS (  
      SELECT 1  
      FROM ClientDocument WITH (NOLOCK)  
      WHERE ClientDocumentID = @ClientDocumentID  
      )  
     )  
   BEGIN  
    INSERT INTO [dbo].ClientDocument (  
     FileDocument  
     ,FileType  
     ,FileExtension  
     ,FileName  
     ,DocumentType  
     ,ContractTypeID  
     ,Description  
     ,ClientID  
     ,CompanyID  
     )  
    VALUES (  
     @FileDocument  
     ,RTRIM(LTRIM(@FileType))  
     ,RTRIM(LTRIM(@FileExtension))  
     ,RTRIM(LTRIM(@FileName))  
     ,@DocumentType  
     ,@ContractTypeID  
     ,RTRIM(LTRIM(@Description))  
     ,@ClientID  
     ,@CompanyID  
     )  
  
    SET @ID = IDENT_CURRENT('ClientDocument')  
   END  
   ELSE  
   BEGIN  
    IF @IsFileUpdate=1   
     BEGIN  
      UPDATE [dbo].ClientDocument  
      SET FileDocument = @FileDocument  
       ,FileType = RTRIM(LTRIM(@FileType))  
       ,FileExtension = RTRIM(LTRIM(@FileExtension))  
       ,FileName = RTRIM(LTRIM(@FileName))  
       ,DocumentType = @DocumentType  
       ,ContractTypeID = @ContractTypeID  
       ,Description = RTRIM(LTRIM(@Description))  
       ,ClientID = @ClientID  
       ,CompanyID=@CompanyID  
      WHERE ClientDocumentID = @ClientDocumentID  
     END  
    ELSE  
     BEGIN  
      UPDATE [dbo].ClientDocument  
      SET DocumentType = @DocumentType  
       ,ContractTypeID = @ContractTypeID  
       ,Description = @Description  
       ,ClientID = @ClientID  
       ,CompanyID=@CompanyID  
      WHERE ClientDocumentID = @ClientDocumentID  
     END  
  
    SET @ID = @ClientDocumentID  
   END  
    
  
  SELECT @ID  
  
  --======================================================================================  
  --Move data to HealthWorks Database From SourcePros  
  --======================================================================================  
--  IF(@ClientID>0)  
--   BEGIN  
--    DECLARE @IsLinked BIT  
--     ,@LinkedServerName NVARCHAR(100)    
--     ,@DatabaseName NVARCHAR(100)  
--     ,@TalentChannelID INT = 0  
--     ,@query NVARCHAR(MAX)=''  
  
--    EXEC dbo.Usp_SC_LinkedServer_Existence    
--     @TalentChannelID = @TalentChannelID  
--     ,@IsLinked = @IsLinked OUTPUT  
--     ,@LinkedServerName = @LinkedServerName OUTPUT  
--     ,@DatabaseName = @DatabaseName OUTPUT   
--     ,@StoredProcedureName = NULL;   
         
--    DECLARE @LinkID VARCHAR(36)  
--     ,@DynamicSQL NVARCHAR(MAX)  
--     ,@RecordCheckQuery NVARCHAR(MAX)=null  
  
--    SELECT @LinkID = LinkID FROM ClientDocument WITH(NOLOCK) WHERE ClientDocumentID=@ID  
  
--    IF(@LinkID IS NULL)  
--     BEGIN  
--      SET @LinkID=NEWID()  
--      UPDATE ClientDocument SET LinkID = @LinkID WHERE ClientDocumentID=@ID  
--     END  
      
--    DECLARE @ClientLinkID VARCHAR(36)  
--     ,@ContractType VARCHAR(50)  
          
--    SELECT @FileDocument=cd.FileDocument  
--     ,@FileType=cd.FileType  
--     ,@FileExtension=cd.FileExtension  
--     ,@FileName=cd.FileName  
--     ,@DocumentType=cd.DocumentType  
--     ,@Description=cd.Description  
--     ,@ClientLinkID=cm.LinkID  
--     ,@ContractType=CTM.ContractTypeText  
--     FROM ClientDocument cd WITH(NOLOCK)   
--     INNER JOIN Clientmaster CM WITH(NOLOCK)  
--      ON CM.ClientID=cd.ClientID  
--     INNER JOIN ContractTypeMaster CTM WITH(NOLOCK)  
--      ON CTM.ContractTypeID=CD.ContractTypeID  
--      WHERE  cd.LINKID = @LinkID  
          
--    DECLARE @RecordCount INT  
          
--    SET @RecordCheckQuery =   
--     'SELECT @ClientID=ClientID  ' +  
--     'FROM [' + @LinkedServerName + '].['+@DatabaseName+'].[dbo].ClientMaster '+  
--     'WHERE LinkID= @ClientLinkID'  
              
--    EXEC sp_executesql @RecordCheckQuery, N'@ClientID INT output, @ClientLinkID VARCHAR(36)', @ClientID OUTPUT,  @ClientLinkID   
  
--    SET @RecordCheckQuery =   
--     'SELECT @ContractTypeID=ContractTypeID  ' +  
--     'FROM [' + @LinkedServerName + '].['+@DatabaseName+'].[dbo].ContractTypeMaster '+  
--     'WHERE ContractTypeText= @ContractType'  
              
--    EXEC sp_executesql @RecordCheckQuery, N'@ContractTypeID INT output, @ContractType VARCHAR(50)', @ContractTypeID OUTPUT,  @ContractType   
  
      
--    SET @RecordCheckQuery =   
--     'SELECT @RecordCount=COUNT(1)  ' +  
--     'FROM [' + @LinkedServerName + '].['+@DatabaseName+'].[dbo].ClientDocument '+  
--     'WHERE LinkID= @LinkID'  
              
--    EXEC sp_executesql @RecordCheckQuery, N'@RecordCount INT output, @LinkID VARCHAR(36)', @RecordCount OUTPUT,  @LinkID        
         
--    IF(@RecordCount=1)  
--     BEGIN  
--      SET @DynamicSQL = '  
--       UPDATE [' + @LinkedServerName + '].['+@DatabaseName+'].[dbo].ClientDocument  
--       SET FileDocument=@FileDocument  
--        ,FileType=@FileType  
--        ,FileExtension=@FileExtension  
--        ,FileName=@FileName  
--        ,DocumentType=@DocumentType  
--        ,Description=@Description  
--        ,ContractTypeID=@ContractTypeID  
--       WHERE LinkID=@LinkID'  
  
--     PRINT @DynamicSQL  
  
--      -- Execute the dynamic SQL  
--      EXEC sp_executesql @DynamicSQL, N'@FileDocument VARBINARY(MAX), @FileType VARCHAR(300), @FileExtension VARCHAR(10), @FileName VARCHAR(255), @DocumentType INT, @Description VARCHAR(255), @ContractTypeID INT, @LinkID VARCHAR(36)'  
--      , @FileDocument, @FileType, @FileExtension,@FileName,@DocumentType,@Description,@ContractTypeID,@LinkID  
--     END  
--    ELSE  
--     BEGIN       
--      DECLARE @CompanyIDEH int=1  
--      SET @DynamicSQL = '  
--       INSERT INTO [' + @LinkedServerName + '].[' + @DatabaseName + '].[dbo].ClientDocument  
--        (FileDocument, FileType, FileExtension, FileName, DocumentType, Description, ContractTypeID, LinkID,CompanyID,ClientID)  
--       VALUES  
--        (@FileDocument, @FileType, @FileExtension, @FileName, @DocumentType, @Description, @ContractTypeID, @LinkID,@CompanyIDEH,@ClientID)'  
--      --PRINT @DynamicSQL  
  
--      -- Execute the dynamic SQL  
--      EXEC sp_executesql @DynamicSQL, N'@FileDocument VARBINARY(MAX), @FileType VARCHAR(300), @FileExtension VARCHAR(10), @FileName VARCHAR(255), @DocumentType INT, @Description VARCHAR(255), @ContractTypeID INT, @LinkID VARCHAR(36), @CompanyIDEH INT, @C
--lientID INT'  
--      , @FileDocument, @FileType, @FileExtension, @FileName, @DocumentType, @Description, @ContractTypeID, @LinkID,@CompanyIDEH,@ClientID  
  
--     END  
--   END   
  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

