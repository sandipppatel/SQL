CREATE PROCEDURE [Beta_Usp_Delete_ClientVideo]  
 -- =============================================  
 -- Author: SHAILESH DESAI  
 -- Create date : 09-Oct-18  
 -- Description : Delete ClientVideo for individual   
 --Parameters : Exec [Usp_Delete_ClientVideo]   
 --return value :null(doesnot exist) and 0(FK REFERENCE constraint)  
  
 -- Hrishikesh Nangare  
 -- Update :  Added  Linked server script   
 -- Date : 16/02/2024  
  
 -- =============================================  
 @CompanyID TINYINT=1  
 ,@ClientVideoID INT= NULL  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  DECLARE @ID INT=1  
  ,@LinkID VARCHAR(36)= NULL  
  
  SET @LinkID = (SELECT LinkID FROM ClientVideo WITH (NOLOCK) WHERE ClientVideoID = @ClientVideoID AND CompanyID=@CompanyID)  
    
  DELETE FROM ClientVideo  
   WHERE ClientVideoID = @ClientVideoID AND CompanyID=@CompanyID  
  
  SELECT @ID  
  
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
  --   @StoredProcedureName = 'Beta_usp_LinkedServer_Delete_ClientVideo';            
  
  --  IF(ISNULL(@IsLinked,0)=1)  
  --   BEGIN  
  --    SET @query = 'EXEC ['+@LinkedServerName+'].['+@DatabaseName+'].dbo.Beta_usp_LinkedServer_Delete_ClientVideo  
  --        @LinkID = ' + ISNULL('N''' + @LinkID + '''', 'NULL')  
  --   END  
      
  --  --print @query  
            
  --  BEGIN TRY  
  --   EXEC sp_executesql @query;  
  --  END TRY  
  --  BEGIN CATCH  
  --   EXEC dbo.Usperrorhandling  
  --  END CATCH;  
  --END   
  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
  SELECT 0  
 END CATCH;  
END

GO

