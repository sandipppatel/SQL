CREATE PROCEDURE [Beta_Usp_Delete_ClientGeneralDocument]  
 -- =============================================  
 -- Author: Haresh Kyada  
 -- Create date : 07/07-2021  
 -- Description : Delete Client GeneralDocument for individual   
 -- =============================================  
 @ClientGeneralDocumentID INT = 0  
 ,@CompanyID tinyint=1  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
     
   DECLARE @LinkID VARCHAR(36)  
   SELECT @LinkID=LinkID  
    FROM ClientGeneralDocument cd with(nolock)   
   WHERE  cd.ClientGeneralDocumentID = @ClientGeneralDocumentID  
  
   DELETE  
   FROM ClientGeneralDocument   
   WHERE ClientGeneralDocumentID = @ClientGeneralDocumentID  
   AND CompanyID = @CompanyID  
    
  
   --Move record to Healthwork Check only LinkServer Here--  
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
    -- @StoredProcedureName = 'Beta_usp_LinkedServer_Delete_ClientGeneralDocument';  
      
    --IF(ISNULL(@IsLinked,0)=1 AND @LinkID IS NOT NULL)  
    -- BEGIN  
    --  SET @query = '  
    --  EXEC [' + @LinkedServerName + '].[' + @DatabaseName + '].[dbo].Beta_usp_LinkedServer_Delete_ClientGeneralDocument  
    --   @LinkID = @LinkID'  
  
    --  -- Execute the dynamic SQL  
    --  EXEC sp_executesql @query, N'@LinkID VARCHAR(36)',@LinkID  
    -- END  
  
  
  SET NOCOUNT OFF;  
 END TRY  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
  SELECT 0  
 END CATCH;  
END

GO

