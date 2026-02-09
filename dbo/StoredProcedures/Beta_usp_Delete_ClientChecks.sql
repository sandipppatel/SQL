CREATE PROCEDURE [Beta_usp_Delete_ClientChecks]  
 -- =============================================  
 -- Author  : Nehal T  
 -- Create date : 25-Aug-17  
 -- Description : Delete ClientChecks for individual   
 --Parameters : Exec [Beta_Usp_Delete_ClientChecks] '493,494'  
 --return value :null(doesnot exist) and 0(FK REFERENCE constraint)  
  
 --  Shilpa Kulkarni  
 --  Update :  Added  Linked server script   
 --- Date : 20/02/2024  
 -- =============================================  
 @CompanyID TINYINT=0,  
 @ClientCheckID INT=0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  DECLARE @ID INT=1  
  DECLARE @ClientCheckLinkIDs Varchar(MAX)  
  
  IF @ClientCheckID IS NOT NULL AND @ClientCheckID>0  
   BEGIN  
    SELECT @ClientCheckLinkIDs=LinkID FROM ClientChecks WITH(NOLOCK) WHERE ClientCheckID=@ClientCheckID   
       
    DELETE FROM ClientChecks  
    WHERE CompanyID=@CompanyID AND ClientCheckID=@ClientCheckID   
   END   
  SELECT @ID  
  
  ----------------------------  Client Check  to be  deleted  from Linked Server   
   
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
   --  @StoredProcedureName = 'Beta_usp_LinkedServer_Delete_ClientChecks';   
           
       
   --  IF(ISNULL(@IsLinked,0)=1)  
   --   BEGIN  
    
   --    SET @query = '  
   --    EXEC [' + @LinkedServerName + '].[' + @DatabaseName + '].[dbo].Beta_usp_LinkedServer_Delete_ClientChecks  
   --     @ClientCheckLinkIDs = @ClientCheckLinkIDs'  
   --   --  PRINT @query  
   --    EXEC sp_executesql @query, N'@ClientCheckLinkIDs VARCHAR(MAX)',  
   --     @ClientCheckLinkIDs  
  
   --   END  
   -- END   
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
  
  SELECT 0  
 END CATCH;  
END

GO

