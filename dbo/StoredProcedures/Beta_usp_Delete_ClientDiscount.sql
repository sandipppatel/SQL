CREATE PROCEDURE [Beta_usp_Delete_ClientDiscount]  
 -- =============================================  
 -- Author  : Haresh Kyada  
 -- Create date : 24-09-2017  
 -- Description : Delete ClientDiscount for individual   
 -- Parameters : Exec [Usp_Delete_ClientDiscount]   
 -- return value :null(doesnot exist) and 0(FK REFERENCE constraint)  
  
 -- Hrishikesh Nangare  
 -- Update :  Added  Linked server script   
 -- Date : 16/02/2024  
 -- =============================================  
 @CompanyID tinyint=1  
 ,@ClientDiscountID INT= NULL  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;    
    
  DECLARE @LinkID varchar(36) = NULL;  
      
  SET @LinkID = (SELECT LinkID from ClientDiscount WITH (NOLOCK) WHERE ClientDiscountID=@ClientDiscountID AND CompanyID=@CompanyID);  
    
  DELETE FROM ClientDiscount  
   WHERE ClientDiscountID=@ClientDiscountID AND CompanyID=@CompanyID;  
    
  SELECT 1  
  
  --======================================================================================  
  -- Move data to HealthWorks Database From SourcePros  
  --======================================================================================  
      
 --  BEGIN  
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
   -- @StoredProcedureName = 'Beta_usp_LinkedServer_Delete_ClientDiscount';     
        
   --IF(ISNULL(@IsLinked,0)=1)      
   -- BEGIN  
   --  SET @query = 'EXEC ['+@LinkedServerName+'].['+@DatabaseName+'].dbo.Beta_usp_LinkedServer_Delete_ClientDiscount    
   --       @LinkID = ' + ISNULL('N''' + @LinkID + '''', 'NULL')  
   -- END  
   --print @query  
            
   --BEGIN TRY  
   -- EXEC sp_executesql @query;  
   --END TRY  
 --  BEGIN CATCH  
    -- EXEC dbo.Usperrorhandling  
   -- END CATCH;  
  -- END   
  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
  
  SELECT 0  
 END CATCH;  
END

GO

