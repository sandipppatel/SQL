CREATE PROCEDURE [Beta_usp_Delete_ClientPartner]  
 -- =============================================  
 -- Author  : Haresh Kyada  
 -- Create date : 24-09-2017  
 -- Description : Delete ClientPartner for individual   
 -- Parameters : Exec [Usp_Delete_ClientPartner] @ClientPartnerID = '1,'  
  
 -- Hrishikesh Nangare  
 -- Update :  Added  Linked server script   
 -- Date : 16/02/2024  
 -- =============================================  
 @CompanyID tinyint=1  
 ,@ClientPartnerID INT = NULL  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  DECLARE @ID INT  
  ,@LinkID VARCHAR(36)= NULL  
  
  SET @LinkID = (SELECT LinkID from ClientPartner WITH (NOLOCK)WHERE ClientPartnerID=@ClientPartnerID AND CompanyID=@CompanyID)  
  
  IF (@ClientPartnerID IS NOT NULL AND @ClientPartnerID <> '')  
   BEGIN  
    DELETE FROM ClientPartner  
    WHERE CompanyID=@CompanyID AND  ClientPartnerID=@ClientPartnerID  
  
    SET @ID = 1  
    SELECT @ID  
   END  
  
  --======================================================================================  
  -- Move data to HealthWorks Database From SourcePros  
  --======================================================================================  
  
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
  --   @StoredProcedureName = 'Beta_usp_LinkedServer_Delete_ClientPartner';   
  
  --  IF(ISNULL(@IsLinked,0)=1)  
  --   BEGIN  
  --    SET @query = 'EXEC ['+@LinkedServerName+'].['+@DatabaseName+'].dbo.Beta_usp_LinkedServer_Delete_ClientPartner  
  --      @LinkID = ' + ISNULL('N''' + @LinkID + '''', 'NULL')  
  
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
  SELECT 0  
 END CATCH;  
END

GO

