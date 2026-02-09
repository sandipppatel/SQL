CREATE PROCEDURE [Beta_usp_Delete_ClientDoableAndDonts]  
-- =============================================  
 -- Author  : Haresh Kyada  
 -- Create date : 24-09-2017  
 -- Description : Delete dbo.ClientDoableAndDonts  
 -- Parameters : Exec [usp_Delete_ClientDoableAndDonts] 0  
 -- return value :null(doesnot exist) and 0(FK REFERENCE constraint)   
   
 -- Hrishikesh Nangare  
 -- Update :  Added  Linked server script   
 -- Date : 16/02/2024       
-- =============================================  
   
 @CompanyID tinyint=1  
 ,@ClientDoableAndDontsID INT = 0   
AS  
BEGIN  
 BEGIN TRY  
 SET NOCOUNT ON;  
    
  DECLARE @ID INT  
  ,@LinkID VARCHAR(36)= NULL  
  
  SET @LinkID = (SELECT LinkID from ClientDoableAndDonts WITH (NOLOCK) WHERE ClientDoableAndDontsID=@ClientDoableAndDontsID AND CompanyID=@CompanyID)  
  
  IF EXISTS (  
    SELECT 1  
    FROM ClientDoableAndDonts WITH(NOLOCK)  
    WHERE ClientDoableAndDontsID = @ClientDoableAndDontsID AND CompanyID=@CompanyID  
    )  
  BEGIN  
   DELETE  
   FROM ClientDoableAndDonts  
   WHERE  ClientDoableAndDontsID = @ClientDoableAndDontsID AND CompanyID=@CompanyID  
  
   SET @ID = @ClientDoableAndDontsID  
  END  
    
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
    -- @StoredProcedureName = 'Beta_usp_LinkedServer_Delete_ClientDoableAndDonts';   
  
    --IF(ISNULL(@IsLinked,0)=1)  
    -- BEGIN  
    --  SET @query = 'EXEC ['+@LinkedServerName+'].['+@DatabaseName+'].dbo.Beta_usp_LinkedServer_Delete_ClientDoableAndDonts  
    --       @LinkID = ' + ISNULL('N''' + @LinkID + '''', 'NULL')  
      
    --  print @query  
            
    --  BEGIN TRY  
    --   EXEC sp_executesql @query;  
    --  END TRY  
    --  BEGIN CATCH  
    --   EXEC dbo.Usperrorhandling  
    --  END CATCH;  
    --END   
  
 END TRY         
 BEGIN CATCH  
   EXEC dbo.uspErrorHandling   
   SELECT 0  
 END CATCH;  
END

GO

