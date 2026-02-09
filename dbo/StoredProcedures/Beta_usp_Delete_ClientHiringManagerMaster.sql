CREATE PROCEDURE [Beta_usp_Delete_ClientHiringManagerMaster]  
 -- =============================================  
 -- Author: HARESH KYADA  
 -- Create date : 25-Jan-16  
 -- Description : Delete ClientHiringManagerMaster for individual   
 --Parameters : Exec [Usp_Delete_ClientHiringManagerMaster]   
 --return value :null(doesnot exist) and 0(FK REFERENCE constraint)  
 -- =============================================  
 @ClientHiringManagerIDs VARCHAR(1000) = NULL  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  DECLARE @ID INT=1  
  DECLARE @ClientHiringManagerLinkIDs Varchar(MAX)  
  
  IF @ClientHiringManagerIDs IS NOT NULL AND @ClientHiringManagerIDs<>''  
   BEGIN  
    SELECT @ClientHiringManagerLinkIDs= STUFF(  
     (SELECT ',' + convert(varchar(36),LinkID )FROM ClientHiringManagerMaster WITH(NOLOCK) WHERE ClientHiringManagerID    
     IN(SELECT ITEM FROM DelimitedSplit8K(@ClientHiringManagerIDs,',')) FOR XML PATH('')),1,1,'')   
  
    IF OBJECT_ID('tempdb..#TempAddressID') IS NOT NULL  
     BEGIN  
      DROP TABLE #TempAddressID   
     END  
  
    CREATE TABLE #TempAddressID (AddressID INT )  
  
    INSERT INTO #TempAddressID(AddressID)  
    SELECT AddressID FROM ClientHiringManagerContactTxn   
     WHERE ClientHiringManagerID  IN(SELECT ITEM FROM DelimitedSplit8K(@ClientHiringManagerIDs,','))  
  
    DELETE FROM ClientHiringManagerContactTxn   
     WHERE ClientHiringManagerID  IN(SELECT ITEM FROM DelimitedSplit8K(@ClientHiringManagerIDs,','))  
  
     
    DELETE FROM ClientHiringManagerMaster  
     WHERE ClientHiringManagerID IN(SELECT ITEM FROM DelimitedSplit8K(@ClientHiringManagerIDs,','))  
  
    DELETE FROM AddressMaster WHERE AddressID IN(SELECT AddressID FROM #TempAddressID)  
  
    DROP TABLE #TempAddressID   
  
  
    --DECLARE @IsLinked BIT  
    --  ,@LinkedServerName NVARCHAR(100)    
    --  ,@DatabaseName NVARCHAR(100)  
    --  ,@TalentChannelID INT = 0  
    --  ,@query NVARCHAR(MAX)=''          
        
  
    -- EXEC dbo.Usp_SC_LinkedServer_Existence    
    --  @TalentChannelID = @TalentChannelID,  
    --  @IsLinked = @IsLinked OUTPUT,    
    --  @LinkedServerName = @LinkedServerName OUTPUT,    
    --  @DatabaseName = @DatabaseName OUTPUT,    
    --  @StoredProcedureName = 'Beta_usp_LinkedServer_Delete_ClientHiringManagerMaster';  
      
    -- IF(ISNULL(@IsLinked,0)=1)  
    --  BEGIN  
    
    --   SET @query = '  
    --   EXEC [' + @LinkedServerName + '].[' + @DatabaseName + '].[dbo].Beta_usp_LinkedServer_Delete_ClientHiringManagerMaster  
    --    @ClientHiringManagerLinkIDs = @ClientHiringManagerLinkIDs'  
    --   -- Print the dynamic SQL  
    --   --PRINT @query  
  
    --   -- Execute the dynamic SQL  
    --   EXEC sp_executesql @query, N'@ClientHiringManagerLinkIDs VARCHAR(MAX)',  
    --    @ClientHiringManagerLinkIDs  
  
    --  END  
  
   END  
  
  SELECT @ID  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
  
  SELECT 0  
 END CATCH;  
END

GO

