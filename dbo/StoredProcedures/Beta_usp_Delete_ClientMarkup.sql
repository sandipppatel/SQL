CREATE PROCEDURE [Beta_usp_Delete_ClientMarkup]  
 -- =============================================  
 -- Author  : Sweta Rana  
 -- Create date : 8-1-2019  
 -- Description : Delete ClientMarkup for individual   
 --Parameters : Exec [Beta_usp_Delete_ClientMarkup]   
 --return value :null(doesnot exist) and 0(FK REFERENCE constraint)  
 -- =============================================  
 @CompanyID tinyint=1  
 ,@MarkupID INT= NULL  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
    
   DECLARE @ID INT=1  
   DECLARE @LinkID VARCHAR(36)=NULL  
    
   SELECT @LinkID=LinkID FROM ClientMarkupMaster WITH(NOLOCK)  
    WHERE MarkupID=@MarkupID AND CompanyID=@CompanyID  
     
  
   DELETE FROM ClientMarkupMaster  
    WHERE MarkupID=@MarkupID AND CompanyID=@CompanyID  
     
     
   SELECT @ID  
  
   --IF(@LinkID IS NOT NULL)  
   -- BEGIN  
   --  --======================================================================================  
   --  --Move data to HealthWorks Database From SourcePros  
   --  --======================================================================================  
   --  IF(@MarkupID>0)  
   --   BEGIN  
   --    DECLARE @IsLinked BIT  
   --     ,@LinkedServerName NVARCHAR(100)    
   --     ,@DatabaseName NVARCHAR(100)  
   --     ,@TalentChannelID INT = 0  
   --     ,@query NVARCHAR(MAX)=''  
  
   --    EXEC dbo.Usp_SC_LinkedServer_Existence    
   --     @TalentChannelID = @TalentChannelID,  
   --     @IsLinked = @IsLinked OUTPUT,    
   --     @LinkedServerName = @LinkedServerName OUTPUT,    
   --     @DatabaseName = @DatabaseName OUTPUT,    
   --     @StoredProcedureName = 'Beta_usp_LinkedServer_Delete_ClientMarkup';   
      
   --    IF(ISNULL(@IsLinked,0)=1)  
   --     BEGIN  
   --      SET @query = 'EXEC ['+@LinkedServerName+'].['+@DatabaseName+'].dbo.Beta_usp_LinkedServer_Delete_ClientMarkup     
   --       @LinkID= ' + ISNULL('N''' + @LinkID + '''', 'NULL')  
  
   --      Print @query    
          
   --      EXEC sp_executesql @query;  
        
   --     END  
   --   END   
   -- END  
  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
  
  SELECT 0  
 END CATCH;  
END

GO

