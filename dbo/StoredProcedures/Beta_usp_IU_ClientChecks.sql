CREATE PROCEDURE [Beta_usp_IU_ClientChecks]  
 -- =============================================  
 -- Author  : Haresh Kyada  
 -- Create date : 06-09-2017    
 -- Description : Insert or update ClientChecks for individual   
  
   --  Author :Shilpa Kulkarni   
   --  Update :  Added  Linked server script   
   ---  Date : 16/02/2024  
 -- =============================================  
  @ClientCheckID INT = 0  
 ,@ClientID INT = 0  
 ,@CheckID INT = 0   
 ,@Summary VARCHAR(2000) = NULL  
 ,@BackgroundAgency VARCHAR(1000) = NULL  
 ,@IsESignAcceptable BIT = 0  
 ,@IMPComplianceNotes VARCHAR(MAX) = NULL  
 ,@CreatedOrModifiedBy INT = 0  
 ,@TypeOfCheckID INT = 0  
 ,@TypeOfCheck VARCHAR(2000) = ''  
 ,@TOCSummary VARCHAR(MAX) = NULL  
 ,@CompanyID TINYINT=1  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  DECLARE @ID INT  
    
  IF (  
    @CheckID <> 0  
    AND @CheckID IS NOT NULL  
    AND @ClientID <> 0  
    AND @ClientID IS NOT NULL      
    )  
  BEGIN  
   IF (@ClientCheckID=0 OR  
     NOT EXISTS (  
      SELECT 1  
      FROM ClientChecks WITH (NOLOCK)  
      WHERE ClientCheckID = @ClientCheckID AND CompanyID=@CompanyID  
      )  
     )  
   BEGIN  
    
    INSERT INTO [dbo].ClientChecks (       
     ClientID  
     ,CheckID  
     ,Summary  
     ,BackgroundAgency  
     ,IsESignAcceptable  
     ,IMPComplianceNotes  
     ,CreatedBy  
     ,CreatedDate  
     ,CompanyID  
     ,LinkID  
     )  
    VALUES (       
      @ClientID  
     ,@CheckID  
     ,@Summary  
     ,@BackgroundAgency  
     ,@IsESignAcceptable  
     ,@IMPComplianceNotes  
     ,@CreatedOrModifiedBy  
     ,GETDATE()  
     ,@CompanyID  
     ,NEWID()  
     )  
  
    SET @ID = IDENT_CURRENT('ClientChecks')  
  
   END  
   ELSE  
   BEGIN  
   
    UPDATE [dbo].ClientChecks  
    SET ClientID = @ClientID  
     ,CheckID = @CheckID  
     ,Summary = @Summary  
     ,BackgroundAgency = @BackgroundAgency  
     ,IsESignAcceptable = @IsESignAcceptable  
     ,IMPComplianceNotes = @IMPComplianceNotes  
     ,ModifiedBy = @CreatedOrModifiedBy  
     ,ModifiedDate = GETDATE()  
     ,CompanyID=@CompanyID  
    WHERE ClientCheckID = @ClientCheckID   
     
    SET @ID = @ClientCheckID   
   END  
  END  
  
  IF(@ID <> 0)  
   BEGIN  
    IF(NOT EXISTS(SELECT 1 FROM TypesOfChecks WITH(NOLOCK) WHERE ClientCheckID=@ID))  
     BEGIN  
       IF (@TypeOfCheckID=0 OR  
      NOT EXISTS (  
       SELECT 1  
       FROM TypesOfChecks WITH (NOLOCK)  
       WHERE TypeOfCheckID = @TypeOfCheckID AND CompanyID=@CompanyID  
       )  
      )  
       BEGIN  
         
        INSERT INTO [dbo].TypesOfChecks (         
         ClientCheckID  
         ,TypeOfCheck  
         ,TOCSummary  
         ,CreatedBy  
         ,CreatedDate  
         ,CompanyID  
         ,Linkid  
         )  
        VALUES (  
          @ID  
         ,ISNULL(@TypeOfCheck,'-')  
         ,@TOCSummary  
         ,@CreatedOrModifiedBy  
         ,GETDATE()  
         ,@CompanyID  
         ,NewID()  
         )  
        END  
     END  
    ELSE  
     BEGIN        
        
      IF ((@TOCSummary IS NULL OR @TOCSummary='' ) AND (@TypeOfCheck IS NULL OR @TypeOfCheck = ''))  
        AND @TypeOfCheckID <> 0  
       BEGIN  
        DELETE FROM TypesOfChecks WHERE TypeOfCheckID = @TypeOfCheckID AND ClientCheckID = @ID  
       END  
      ELSE  
       BEGIN  
        
        UPDATE TypesOfChecks   
         SET ClientCheckID = @ID  
          ,TypeOfCheck = ISNULL(@TypeOfCheck,'-')  
          ,TOCSummary = @TOCSummary  
          ,ModifiedBy = @CreatedOrModifiedBy  
          ,ModifiedDate = GETDATE()  
          ,CompanyID=@CompanyID  
        WHERE TypeOfCheckID=@TypeOfCheckID   
          
       END  
     END       
   END  
  
  SELECT @ID  
  
  ----------------------------  Client CheckList  Transaction to  insert update  in Linked Server   
   
   --BEGIN  
   -- DECLARE @IsLinked BIT  
   --  ,@LinkedServerName NVARCHAR(100)    
   --  ,@DatabaseName NVARCHAR(100)  
   --  ,@TalentChannelID INT = 0  
   --  ,@query NVARCHAR(MAX)=''  
   --  ,@LinkID VARCHAR(36) = NULL   
   --  ,@LinkIDForTypeCheck VARCHAR(36) = NULL   
   
   -- EXEC dbo.Usp_SC_LinkedServer_Existence    
   --  @TalentChannelID = @TalentChannelID,  
   --  @IsLinked = @IsLinked OUTPUT,    
   --  @LinkedServerName = @LinkedServerName OUTPUT,    
   --  @DatabaseName = @DatabaseName OUTPUT,    
   --  @StoredProcedureName = 'Beta_usp_LinkedServer_IU_ClientChecks';   
  
       
   --  Select * from TypesOfChecks WHERE ClientCheckID= @ID  
   --  SET @LinkID = (SELECT LinkID FROM ClientChecks  WITH(NOLOCK) WHERE ClientCheckID=@ClientCheckID)  
   --                 SET @LinkIDForTypeCheck = (SELECT LinkID FROM TypesOfChecks  WITH(NOLOCK) WHERE ClientCheckID=@ID)  
       
   --  IF(@LinkID IS NULL)  
   --   BEGIN  
   --    SET @LinkID=NEWID()  
   --     UPDATE ClientChecks SET LinkID = @LinkID  WHERE ClientCheckID=@ID  
   --   END  
   --   IF(@LinkIDForTypeCheck IS NULL)  
   --   BEGIN  
   --    SET @LinkIDForTypeCheck=NEWID()  
   --      UPDATE TypesOfChecks SET LinkID =  @LinkIDForTypeCheck  WHERE TypeOfCheckID=@TypeOfCheckID  
   --   END  
  
                
   --   Declare @LinkIDForClient VARCHAR(36)=NULL  
   --   SELECT @LinkIDForClient = LinkID FROM ClientMaster  WITH(NOLOCK) WHERE ClientID=@ClientID  
           
   -- IF(ISNULL(@IsLinked,0)=1)  
   --           BEGIN  
   --            SET @query = 'EXEC ['+@LinkedServerName+'].['+@DatabaseName+'].dbo.Beta_usp_LinkedServer_IU_ClientChecks     
   --                                              @CheckID = ' + ISNULL(CAST(@CheckID AS NVARCHAR(3)), 'NULL') + ',  
   --                    @Summary = ' + ISNULL('N''' + @Summary + '''', 'NULL') + ',  
   --                    @BackgroundAgency = ' + ISNULL('N''' + @BackgroundAgency + '''', 'NULL') + ',  
   --                    @IsESignAcceptable = ' + ISNULL(CAST(@IsESignAcceptable AS NVARCHAR(1)), 'NULL') + ',  
   --                    @IMPComplianceNotes = ' + ISNULL('N''' + @IMPComplianceNotes + '''', 'NULL') + ',  
   --                       @TypeOfCheckID = ' + ISNULL(CAST(@TypeOfCheckID AS VARCHAR(3)), 'NULL') + ',  
   --                    @TypeOfCheck = '+ ISNULL('N''' + @TypeOfCheck + '''', 'NULL') + ',  
   --                    @TOCSummary = ' + ISNULL('N''' + @TOCSummary + '''', 'NULL') + ',  
   --                    @LinkID = ' + ISNULL('N''' + @LinkID + '''', 'NULL') + ',  
   --                    @LinkIDForTypeCheck = ' + ISNULL('N''' + @LinkIDForTypeCheck + '''', 'NULL') + ',  
   --                    @LinkIDForClient = ' + ISNULL('N''' + @LinkIDForClient + '''', 'NULL')  
   --               --print @query  
   --               EXEC sp_executesql @query;  
   --            END  
   -- END   
 END TRY  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

