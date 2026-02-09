CREATE PROCEDURE [Beta_usp_IU_ClientHiringEmail]  
 -- =============================================  
 -- Author: HARESH KYADA  
 -- Create date : 09/12/2017  
 -- Description : Insert or update ClientHiringEmail for individual   
 /*  
 Parameters : Exec [Usp_IU_ClientHiringEmail]   
*/  
 -- =============================================  
 @ClientID INT = 0  
 ,@HiringEmailText VARCHAR(MAX) = NULL  
 ,@CompanyID TINYINT=NULL  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  DECLARE @ID INT  
  
  IF (@ClientID <> 0 AND @ClientID IS NOT NULL)  
   BEGIN  
    IF (@HiringEmailText <> '' AND @HiringEmailText IS NOT NULL)  
     BEGIN  
      IF ( NOT EXISTS ( SELECT 1 FROM ClientHiringEmail WITH (NOLOCK) WHERE ClientID = @ClientID))  
       BEGIN  
        INSERT INTO [dbo].ClientHiringEmail (ClientID,HiringEmailText,CompanyID)  
         VALUES (@ClientID,@HiringEmailText,@CompanyID)  
       END  
      ELSE  
       BEGIN  
        UPDATE [dbo].ClientHiringEmail  
         SET HiringEmailText = @HiringEmailText  
          ,CompanyID=@CompanyID  
        WHERE ClientID = @ClientID  
       END  
     END  
    ELSE  
     BEGIN  
      DELETE ClientHiringEmail  
       WHERE ClientID = @ClientID  
     END  
   END  
  
  SELECT @ID  
  
  --IF(@ClientID>0)  
  -- BEGIN  
      
  --  DECLARE @IsLinked BIT  
  --   ,@LinkedServerName NVARCHAR(100)    
  --   ,@DatabaseName NVARCHAR(100)  
  --   ,@TalentChannelID INT = 0  
  --   ,@query NVARCHAR(MAX)=''          
  --   ,@ClientLinkID VARCHAR(36)  
  
  --  SELECT @ClientLinkID=LinkID FROM ClientMaster CM WITH(NOLOCK) WHERE ClientID=@ClientID  
  
  --  EXEC dbo.Usp_SC_LinkedServer_Existence    
  --   @TalentChannelID = @TalentChannelID,  
  --   @IsLinked = @IsLinked OUTPUT,    
  --   @LinkedServerName = @LinkedServerName OUTPUT,    
  --   @DatabaseName = @DatabaseName OUTPUT,    
  --   @StoredProcedureName = 'Beta_usp_LinkedServer_IU_ClientHiringEmail';  
      
  --  IF(ISNULL(@IsLinked,0)=1 AND @ClientLinkID IS NOT NULL)  
  --   BEGIN  
    
  --    SET @query = '  
  --    EXEC [' + @LinkedServerName + '].[' + @DatabaseName + '].[dbo].Beta_usp_LinkedServer_IU_ClientHiringEmail  
  --     @ClientLinkID =@ClientLinkID,  
  --     @HiringEmailText=@HiringEmailText'  
  --    -- Print the dynamic SQL  
  --    PRINT @query  
  
  --    -- Execute the dynamic SQL  
  --    EXEC sp_executesql @query, N'@ClientLinkID VARCHAR(36),@HiringEmailText VARCHAR(MAX)',  
  --     @ClientLinkID,@HiringEmailText  
  
  --   END  
  -- END  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

