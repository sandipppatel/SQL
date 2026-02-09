CREATE PROCEDURE [Beta_Usp_IU_ClientDivision]  
 -- =============================================  
 -- Author: SHAILESH DESAI  
 -- Create date : 08-Oct-2018  
 -- Description : Insert or update ClientDivision for individual   
 /*Parameters : Exec [Beta_Usp_IU_ClientDivision] "Test",1,1246  
*/  
 -- =============================================  
 @ClientDivisionID INT = 0  
 ,@DivisionTypeText VARCHAR(255) = NULL  
 ,@ClientID INT = 0  
 ,@CreatedOrModifiedBy INT = 0  
 ,@CompanyID TINYINT=NULL  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  DECLARE @ID INT  
     
  IF ( @ClientID <> 0 )  
  BEGIN  
   IF (@ClientDivisionID=0 OR  
     NOT EXISTS (  
      SELECT 1  
      FROM ClientDivision WITH (NOLOCK)  
      WHERE ClientDivisionID = @ClientDivisionID  
      )  
     )  
   BEGIN  
    INSERT INTO [dbo].ClientDivision (  
     [DivisionTypeText]  
     ,ClientID  
     ,CreatedBy  
     ,CreatedDate  
     ,CompanyID  
     )  
    VALUES (  
     @DivisionTypeText  
     ,@ClientID  
     ,@CreatedOrModifiedBy  
     ,GETDATE()  
     ,@CompanyID  
     )  
  
    SET @ID = IDENT_CURRENT('ClientDivision')  
   END  
   ELSE  
   BEGIN  
    UPDATE [dbo].ClientDivision  
    SET [DivisionTypeText] = @DivisionTypeText  
     ,ClientID = @ClientID  
     ,ModifiedBy = @CreatedOrModifiedBy  
     ,ModifiedDate = GETDATE()  
     ,CompanyID=@CompanyID  
    WHERE ClientDivisionID = @ClientDivisionID  
  
    SET @ID = @ClientDivisionID  
   END  
  END  
  SELECT @ID  
  -- Record Move to HeathWorks  
  --IF(@ID>0)  
  -- BEGIN  
  --  --Move record to Healthwork Check only LinkServer Here--  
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
  --   @StoredProcedureName = 'Beta_usp_LinkedServer_IU_ClientDivision';  
      
  --  IF(ISNULL(@IsLinked,0)=1)  
  --   BEGIN          
  --    DECLARE @LinkID VARCHAR(36)=NULL  
  --     ,@ClientLinkID VARCHAR(36)=NULL  
         
  --    SELECT @ClientLinkID=LinkID FROM ClientMaster WITH(NOLOCK) WHERE ClientID=@ClientID          
  --    SELECT @LinkID=LinkID FROM ClientDivision WITH(NOLOCK) WHERE ClientDivisionID=@ID   
       
  --    IF(@LinkID IS NULL)  
  --     BEGIN  
  --      SET @LinkID=NEWID()  
  --      UPDATE ClientDivision  SET LinkID=@LinkID WHERE ClientDivisionID=@ID   
  --     END  
  
  --    SET @query = '  
  --     EXEC [' + @LinkedServerName + '].[' + @DatabaseName + '].[dbo].Beta_usp_LinkedServer_IU_ClientDivision  
  --      @LinkID = @LinkID,  
  --      @ClientLinkID = @ClientLinkID,  
  --      @DivisionTypeText = @DivisionTypeText'  
  
  --    -- Print the dynamic SQL  
  --    PRINT @query  
  
  --    -- Execute the dynamic SQL  
  --    EXEC sp_executesql @query, N'@LinkID VARCHAR(36), @ClientLinkID VARCHAR(36), @DivisionTypeText VARCHAR(255)',  
  --     @LinkID , @ClientLinkID, @DivisionTypeText  
  --   END  
  -- END  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

