CREATE PROCEDURE [Beta_usp_IU_SubClient]  
 -- =============================================  
-- Author :HARESH KYADA   
-- Create date : 09/13/2017  
 -- Description : Insert or update SubClient for individual   
 /*Parameters : Exec [Usp_IU_SubClient]   
  
 -- Hrishikesh Nangare  
 -- Update :  Added  Linked server script   
 -- Date : 16/02/2024  
*/  
 -- =============================================  
 @SubClientID INT = 0  
 ,@SubClientDescription VARCHAR(500) = NULL  
 ,@ClientID INT = 0  
 ,@SubClientCode VARCHAR(50) = NULL  
 ,@CompanyID TINYINT=NULL  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  DECLARE @ID INT    
  
  IF (  
    @SubClientDescription <> ''  
    AND @SubClientDescription IS NOT NULL  
    AND @ClientID <> 0  
    AND @ClientID IS NOT NULL  
    )  
  BEGIN  
   IF (  
     NOT EXISTS (  
      SELECT 1  
      FROM SubClient WITH (NOLOCK)  
      WHERE SubClientID = @SubClientID  
      )  
     )  
   BEGIN  
    INSERT INTO [dbo].SubClient (  
     SubClientDescription  
     ,ClientID  
     ,SubClientCode  
     ,CompanyID       
     )  
    VALUES (  
     @SubClientDescription  
     ,@ClientID  
     ,@SubClientCode  
     ,@CompanyID   
     )  
  
    SET @ID = IDENT_CURRENT('SubClient')  
   END  
   ELSE  
   BEGIN  
    UPDATE [dbo].SubClient  
    SET SubClientDescription = @SubClientDescription  
     ,ClientID = @ClientID  
     ,SubClientCode = @SubClientCode  
     ,CompanyID=@CompanyID  
    WHERE SubClientID = @SubClientID  
    SET @ID = @SubClientID  
   END  
  END  
  
  SELECT @ID  
  
  --======================================================================================  
  -- Move data to HealthWorks Database From SourcePros  
  --======================================================================================  
  
  --IF(@ID>0)  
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
  --   @StoredProcedureName = 'Beta_usp_LinkedServer_IU_SubClient';   
  
  --  IF(ISNULL(@IsLinked,0)=1)  
  --   BEGIN  
  --    DECLARE @LinkID VARCHAR(36)=NULL  
  --    ,@ClientLinkID VARCHAR(36)=NULL  
  
  --    SELECT @LinkID=LinkID FROM SubClient WITH(NOLOCK) WHERE SubClientID = @ID  
  
  --    IF(@LinkID IS NULL)  
  --     BEGIN  
  --      SET @LinkID=NEWID()  
  --      UPDATE SubClient SET LinkID=@LinkID WHERE SubClientID = @ID  
  --     END   
        
  --    SELECT @ClientLinkID = LinkID FROM ClientMaster WITH(NOLOCK) WHERE ClientID=@ClientID   
        
  --    SET @query = 'EXEC ['+@LinkedServerName+'].['+@DatabaseName+'].dbo.Beta_usp_LinkedServer_IU_SubClient  
  --         @SubClientDescription = ' + ISNULL('N''' + @SubClientDescription + '''', 'NULL')+',  
  --         @SubClientCode = ' + ISNULL('N''' + @SubClientCode + '''', 'NULL')+',             
  --         @LinkID = ' + ISNULL('N''' + @LinkID + '''', 'NULL')+',  
  --         @ClientLinkID = ' + ISNULL('N''' + @ClientLinkID + '''', 'NULL')  
      
  --    --print @query  
            
  --    BEGIN TRY  
  --     EXEC sp_executesql @query;  
  --    END TRY  
  --    BEGIN CATCH  
  --     EXEC dbo.Usperrorhandling  
  --    END CATCH;  
  --   END  
  --END   
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

