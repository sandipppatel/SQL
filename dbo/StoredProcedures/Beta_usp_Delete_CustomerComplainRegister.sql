CREATE PROCEDURE [Beta_usp_Delete_CustomerComplainRegister]  
-- =============================================  
 -- Author  : Haresh Kyada  
 -- Create date : 24-09-2017  
 -- Description : Delete  CustomerComplainRegister (Do Softdelete here...)  
 -- Parameters : Exec [usp_Delete_CustomerComplainRegister] 0  
 -- return value :null(doesnot exist) and 0(FK REFERENCE constraint)    
   
 -- Hrishikesh Nangare  
 -- Update :  Added  Linked server script   
 -- Date : 16/02/2024      
-- =============================================  
 -- Parameters for  CustomerComplainRegister Table   
 @CompanyID tinyint=1  
 ,@CustomerComplainRegisterID INT = 0   
AS  
BEGIN  
 BEGIN TRY  
 SET NOCOUNT ON;  
    
  DECLARE @ID INT  
  ,@LinkID varchar(36) = NULL  
      
  SET @LinkID = (SELECT LinkID FROM CustomerComplainRegister WITH (NOLOCK) WHERE CustomerComplainRegisterID = @CustomerComplainRegisterID AND CompanyID=@CompanyID)   
  
  
  IF EXISTS (  
    SELECT 1  
    FROM CustomerComplainRegister WITH(NOLOCK)  
    WHERE CustomerComplainRegisterID = @CustomerComplainRegisterID AND CompanyID=@CompanyID  
    )  
  BEGIN  
   UPDATE CustomerComplainRegister SET IsActive = 0  
   WHERE CustomerComplainRegisterID = @CustomerComplainRegisterID AND CompanyID=@CompanyID  
  
   SET @ID = @CustomerComplainRegisterID  
  END  
    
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
  --   @StoredProcedureName = 'Beta_usp_LinkedServer_Delete_CustomerComplainRegister';     
        
  --  IF(ISNULL(@IsLinked,0)=1)      
  
  --    SET @query = 'EXEC ['+@LinkedServerName+'].['+@DatabaseName+'].dbo.Beta_usp_LinkedServer_Delete_CustomerComplainRegister    
  --         @LinkID = ' + ISNULL('N''' + @LinkID + '''', 'NULL')  
  
  --  print @query  
            
  --  BEGIN TRY  
  --  EXEC sp_executesql @query;  
  --  END TRY  
  --  BEGIN CATCH  
  --  EXEC dbo.Usperrorhandling  
  --  END CATCH;  
  --END   
  
 END TRY         
 BEGIN CATCH  
   EXEC dbo.uspErrorHandling   
   SELECT 0  
 END CATCH;  
END

GO

