CREATE PROCEDURE [Beta_usp_Delete_SubClient]  
 -- =============================================  
 -- Author  : Haresh Kyada  
 -- Create date : 24-09-2017  
 -- Description : Delete SubClient for individual   
 -- Parameters : Exec [Usp_Delete_SubClient]   
 -- return value : null(doesnot exist) and 0(FK REFERENCE constraint)  
  
 -- Hrishikesh Nangare  
 -- Update :  Added  Linked server script   
 -- Date : 16/02/2024  
 -- =============================================  
 @CompanyID tinyint=1  
 ,@SubClientID INT = 0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  DECLARE @ID INT=1  
  ,@LinkID VARCHAR(36)= NULL  
  
  SELECT @LinkID=LinkID FROM SubClient WITH(NOLOCK) WHERE SubClientID=@SubClientID AND CompanyID=@CompanyID  
     
  DELETE FROM SubClient   
    WHERE SubClientID=@SubClientID AND CompanyID=@CompanyID  
           
  SELECT @ID  
  
  --======================================================================================  
  -- Move data to HealthWorks Database From SourcePros  
  --======================================================================================  
  
     
  --DECLARE @IsLinked BIT  
  -- ,@LinkedServerName NVARCHAR(100)    
  -- ,@DatabaseName NVARCHAR(100)  
  -- ,@TalentChannelID INT = 0  
  -- ,@query NVARCHAR(MAX)=''       
   
  --EXEC dbo.Usp_SC_LinkedServer_Existence    
  -- @TalentChannelID = @TalentChannelID,  
  -- @IsLinked = @IsLinked OUTPUT,    
  -- @LinkedServerName = @LinkedServerName OUTPUT,    
  -- @DatabaseName = @DatabaseName OUTPUT,    
  -- @StoredProcedureName = 'Beta_usp_LinkedServer_Delete_SubClient';   
  
  --IF(ISNULL(@IsLinked,0)=1)  
  -- BEGIN  
  --  SET @query = 'EXEC ['+@LinkedServerName+'].['+@DatabaseName+'].dbo.Beta_usp_LinkedServer_Delete_SubClient  
  --       @LinkID = ' + ISNULL('N''' + @LinkID + '''', 'NULL')  
    
  --  print @query  
          
  --  BEGIN TRY  
  --   EXEC sp_executesql @query;  
  --  END TRY  
  --  BEGIN CATCH  
  --   EXEC dbo.Usperrorhandling  
  --  END CATCH;  
  -- END  
    
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
  
  SELECT 0  
 END CATCH;  
END

GO

