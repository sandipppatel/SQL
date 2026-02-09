CREATE PROCEDURE [Beta_usp_Delete_ClientDocument]  
 -- =============================================  
 -- Author  : Haresh Kyada  
 -- Create date : 24-09-2017  
 -- Description : Delete ClientDocument for individual   
 --Parameters : Exec [Usp_Delete_ClientDocument]   
 --return value :null(doesnot exist) and 0(FK REFERENCE constraint)  
  
 -- Hrishikesh Nangare  
 -- Update :  Added  Linked server script   
 -- Date : 16/02/2024  
 -- =============================================  
 @CompanyID tinyint=1  
 ,@ClientDocumentID INT= NULL  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  DECLARE @ID INT=1  
  ,@LinkID VARCHAR(36)=NULL  
  
  SET @LinkID = (SELECT LinkID from ClientDocument WITH(NOLOCK) WHERE ClientDocumentID=@ClientDocumentID AND CompanyID=@CompanyID);  
     
  DELETE FROM ClientDocument  
    WHERE ClientDocumentID=@ClientDocumentID AND CompanyID=@CompanyID  
    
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
  --  @StoredProcedureName = 'Beta_usp_LinkedServer_Delete_ClientDocument';   
  
  -- IF(ISNULL(@IsLinked,0)=1)  
  --  BEGIN  
  --   SET @query =  'EXEC [' + @LinkedServerName + '].' + @DatabaseName + '.dbo.Beta_usp_LinkedServer_Delete_ClientDocument  
  --    @LinkID = ' + ISNULL('N''' + @LinkID + '''', 'NULL')   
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

