CREATE PROCEDURE [Beta_usp_Delete_ClientDivision]  
 -- =============================================  
 -- Author  : SHAILESH DESAI  
 -- Create date : 08-10-2018  
 -- Description : Delete ClientDivision for individual   
 --Parameters : Exec [Beta_usp_Delete_ClientDivision]   
 --return value :null(doesnot exist) and 0(FK REFERENCE constraint)  
 -- =============================================  
 @CompanyID tinyint=1  
 ,@ClientDivisionID INT= NULL  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
     
    
  
  -- Record delete from HeathWorks  
  IF(@ClientDivisionID>0)  
   --BEGIN  
   -- --Move record to Healthwork Check only LinkServer Here--  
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
   --  @StoredProcedureName = 'Beta_usp_LinkedServer_Delete_ClientDivision';  
      
   -- IF(ISNULL(@IsLinked,0)=1)  
   --  BEGIN  
   --   DECLARE @LinkID VARCHAR(36)=NULL  
         
   --   SELECT @LinkID=LinkID FROM ClientDivision WITH(NOLOCK) WHERE ClientDivisionID=@ClientDivisionID   
       
   --   IF(@LinkID IS NULL)  
   --    BEGIN  
   --     SET @LinkID=NEWID()  
   --     UPDATE ClientDivision  SET LinkID=@LinkID WHERE ClientDivisionID=@ClientDivisionID   
   --    END  
  
   --   SET @query = '  
   --    EXEC [' + @LinkedServerName + '].[' + @DatabaseName + '].[dbo].Beta_usp_LinkedServer_Delete_ClientDivision  
   --     @LinkID = @LinkID'  
  
   --   -- Print the dynamic SQL  
   --   PRINT @query  
  
   --   -- Execute the dynamic SQL  
   --   EXEC sp_executesql @query, N'@LinkID VARCHAR(36)',  
   --    @LinkID   
   --  END  
   --END  
  
   DELETE FROM ClientDivision  
   WHERE ClientDivisionID = @ClientDivisionID AND CompanyID=@CompanyID  
  
  SELECT 1  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
  
  SELECT 0  
 END CATCH;  
END

GO

