CREATE PROCEDURE [Beta_usp_Delete_ClientInteraction]  
 -- =============================================  
 -- Author  : SHAILESH DESAI  
 -- Create date : 08-Oct-2018  
 -- Description : Delete ClientInteraction for individual   
 --Parameters : Exec [Beta_usp_Delete_ClientInteraction]   
 --return value :null(doesnot exist) and 0(FK REFERENCE constraint)  
  
 -- Hrishikesh Nangare  
 -- Update :  Added  Linked server script   
 -- Date : 16/02/2024  
 -- =============================================  
 @CompanyID tinyint=1  
 ,@ClientInteractionID INT= NULL  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  DECLARE @ID INT=1  
  ,@LinkID VARCHAR(36)= NULL  
  
  SET @LinkID = (SELECT LinkID from ClientInteraction WITH (NOLOCK) WHERE ClientInteractionID=@ClientInteractionID AND CompanyID=@CompanyID)  
  
  DELETE FROM ClientInteraction  
    WHERE ClientInteractionID=@ClientInteractionID AND CompanyID=@CompanyID  
    
  SELECT @ID  
    
  --======================================================================================  
  -- Move data to HealthWorks Database From SourcePros  
  --======================================================================================  
  
  --BEGIN  
  -- DECLARE @IsLinked BIT  
  --  ,@LinkedServerName NVARCHAR(100)    
  --  ,@DatabaseName NVARCHAR(100)  
  --  ,@TalentChannelID INT = 0  
  --  ,@query NVARCHAR(MAX)=''       
   
  -- EXEC dbo.Usp_SC_LinkedServer_Existence    
  --  @TalentChannelID = @TalentChannelID,  
  --  @IsLinked = @IsLinked OUTPUT,    
  --  @LinkedServerName = @LinkedServerName OUTPUT,    
  --  @DatabaseName = @DatabaseName OUTPUT,    
  --  @StoredProcedureName = 'Beta_usp_LinkedServer_Delete_ClientInteraction';   
       
  
  -- IF(ISNULL(@IsLinked,0)=1)  
  --  BEGIN  
  --   SET @query = 'EXEC ['+@LinkedServerName+'].['+@DatabaseName+'].dbo.Beta_usp_LinkedServer_Delete_ClientInteraction  
  --      @LinkID = ' + ISNULL('N''' + @LinkID + '''', 'NULL')  
  --  END  
  
    
            
  -- BEGIN TRY  
  --  EXEC sp_executesql @query;  
  -- END TRY  
  -- BEGIN CATCH  
  --  EXEC dbo.Usperrorhandling  
  -- END CATCH;  
  --END   
  
 END TRY  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
  SELECT 0  
 END CATCH;  
END

GO

