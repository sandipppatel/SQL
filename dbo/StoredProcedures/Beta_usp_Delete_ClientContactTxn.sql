CREATE PROCEDURE [Beta_usp_Delete_ClientContactTxn]  
 -- =============================================  
 -- Author: HARESH KYADA  
 -- Create date : 25-Jan-16  
 -- Description : Delete ClientContactTxn for individual   
 --Parameters : Exec [Beta_Usp_Delete_ClientContactTxn]  '2229,2230'  
 --return value :null(doesnot exist) and 0(FK REFERENCE constraint)  
  
    --  Shilpa Kulkarni  
 --  Update :  Added  Linked server script   
 ---   Date : 15/02/2024  
 -- =============================================  
 @ClientContactTxnIDs VARCHAR(1000)= NULL  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  DECLARE @ID INT=1  
   
  DECLARE @ClientContactTxnLinkIDs Varchar(MAX)  
  
  IF @ClientContactTxnIDs IS NOT NULL AND @ClientContactTxnIDs<>''  
   BEGIN  
    SELECT @ClientContactTxnLinkIDs= STUFF(  
     (SELECT ',' + convert(varchar(36),LinkID )FROM ClientContactTxn WITH(NOLOCK) WHERE ClientContactTxnID  
     IN(SELECT ITEM FROM DelimitedSplit8K(@ClientContactTxnIDs,',')) FOR XML PATH('')),1,1,'')   
       
        
     DELETE FROM ClientContactTxn  
     WHERE ClientContactTxnID IN(SELECT item from DelimitedSplit8K(@ClientContactTxnIDs,','))   
   END   
  SELECT @ID  
  
   ----------------------------  Client Contact  Transaction to  delete  in Linked Server   
   
    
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
    -- @StoredProcedureName = 'Beta_usp_LinkedServer_Delete_ClientContactTxn';   
           
    --  DECLARE @query1 NVARCHAR(MAX);  
      
    -- IF ISNULL(@IsLinked, 0) = 1  
    --  BEGIN  
    --    SET @query =  'EXEC [' + @LinkedServerName + '].[' + @DatabaseName + '].dbo.Beta_usp_LinkedServer_Delete_ClientContactTxn  
    --      @ClientContactTxnLinkIDs = @ClientContactTxnLinkIDs'  
         
    --    EXEC sp_executesql @query, N'@ClientContactTxnLinkIDs VARCHAR(MAX)',  
    --    @ClientContactTxnLinkIDs  
    --  END;  
       
  END TRY  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
  SELECT 0  
 END CATCH;  
END

GO

