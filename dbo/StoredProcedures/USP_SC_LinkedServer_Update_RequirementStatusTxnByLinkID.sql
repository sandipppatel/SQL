
  
CREATE PROCEDURE [dbo].[USP_SC_LinkedServer_Update_RequirementStatusTxnByLinkID]   
 --=============================================  
 -- Author :Sandip Patel.  
 -- Create date : 14Mar2024  
 -- Description : Update Requirement Status with close when Submission count is reach to job positions.  
 -- Exec [dbo].[USP_SC_U_RequirementStatusTxn] 
 ---- updated by chaitali shinde 13/6/2025 added check to avoid duplicates records in RequirementStatusCommentTxn table  
 --============================================= */  
 @LinkID NVARCHAR(100) = NULL   
AS  
BEGIN  
 BEGIN TRY  
 SET NOCOUNT ON;  
 DECLARE @RequirementID int = 0, @CompanyID TINYINT= 1,  @CreatedOrModifiedBy INT = 55 ,  @StatusID int = 0,  
   @StatusComment  VARCHAR(500) = 'Requirement is closed, due to no of submission reached to total positions in Elevance Health ATS.'  
 DECLARE @oldStatusId INT =0, @ReOpenDate DATETIME     
 -------------------------------------  
 -------------------------------------  SourcePros  
 -------------------------------------  
  
 IF EXISTS(SELECT 1 FROM TalentArbor.dbo.RequirementMaster  WITH (NOLOCK) WHERE LinkID = @LinkID)  
 BEGIN  
  
  
 Select @StatusID = StatusID from TalentArbor.dbo.StatusMaster Where StatusName = 'Closed'  
 SELECT @RequirementID =  RequirementID  FROM TalentArbor.dbo.RequirementMaster  WITH (NOLOCK) WHERE LinkID = @LinkID  
   
 IF @StatusID  > 0 and @RequirementID > 0   
  BEGIN  
   IF NOT EXISTS (SELECT 1 FROM TalentArbor.dbo.RequirementStatusTxn  WITH (NOLOCK) WHERE RequirementID = @RequirementID)  
     BEGIN  
     INSERT INTO  TalentArbor.dbo.RequirementStatusTxn (StatusID, ModifiedStatusDate,RequirementID,CompanyID )  
      VALUES(@StatusID, GETDATE(),@RequirementID,@CompanyID )  
       
     IF(len(@StatusComment)<=0 OR @StatusComment IS NULL)  
      BEGIN  
       INSERT INTO TalentArbor.dbo.RequirementStatusCommentTxn(RequirementID,StatusID,Comment,CompanyID,CreatedBy,CreatedDate)  
       VALUES(@RequirementID,@StatusID,'--',@CompanyID,@CreatedOrModifiedBy,GETDATE())  
      END  
  
     INSERT INTO TalentArbor.dbo.RequirementDates(RequirementID,CreatedDate,ModifiedDate,ReOpenDate,CompanyID)  
      VALUES(@RequirementID, GETDATE(),GETDATE(), NULL,@CompanyID )  
    END  
   ELSE  
    BEGIN  
     
     
     IF (@StatusID IN (1, 11))  
      BEGIN  
       SET @ReOpenDate = GETDATE()  
      END  
     ELSE  
      BEGIN  
       SET @ReOpenDate = null  
      END  
     
     SELECT @oldStatusId= StatusID FROM TalentArbor.dbo.RequirementStatusTxn WHERE RequirementID = @RequirementID    
     IF ((@StatusID IN (1, 11)))  
      BEGIN  
       IF  EXISTS (SELECT 1 FROM TalentArbor.dbo.RequirementDates  WITH (NOLOCK) WHERE RequirementID = @RequirementID)  
        BEGIN  
         UPDATE TalentArbor.dbo.RequirementDates   
         SET ReOpenDate = @ReOpenDate  
         ,CompanyID=@CompanyID  
         ,ModifiedDate = GETDATE()   
         WHERE RequirementID = @RequirementID  
        END   
      END  
     ELSE  
      BEGIN  
        UPDATE  TalentArbor.dbo.REQUIREMENTDATES   
        SET ModifiedDate = GETDATE()  
         ,CompanyID=@CompanyID   
        WHERE RequirementID = @RequirementID  
      END  
    UPDATE TalentArbor.dbo.RequirementStatusTxn    
     SET ModifiedStatusDate = GETDATE()    
     ,StatusID = @StatusID  
     ,CompanyID=@CompanyID  
    WHERE RequirementID = @RequirementID   
   END  
      
   --IF(@RequirementID>0 AND @oldStatusId!=@StatusID)  
   --BEGIN   
   --  INSERT INTO TalentArbor.dbo.RequirementStatusCommentTxn(RequirementID,StatusID,Comment,CompanyID,CreatedBy,CreatedDate)  
   --  VALUES(@RequirementID,@StatusID,@StatusComment,@CompanyID,@CreatedOrModifiedBy,GETDATE())  
   --END  
   --ELSE IF(len(@StatusComment)>0 OR @StatusComment IS NOT NULL)  
   --BEGIN  
   -- INSERT INTO TalentArbor.dbo.RequirementStatusCommentTxn(RequirementID,StatusID,Comment,CompanyID,CreatedBy,CreatedDate)  
   --  VALUES(@RequirementID,@StatusID,@StatusComment,@CompanyID,@CreatedOrModifiedBy,GETDATE())  
   --END  
    IF (
       @RequirementID > 0 AND
      (
        @oldStatusId != @StatusID
        OR (@StatusComment IS NOT NULL AND LEN(@StatusComment) > 0)
      ))
  BEGIN
     IF NOT EXISTS (
             SELECT 1 FROM RequirementStatusCommentTxn
                 WHERE RequirementID = @RequirementID
                  AND StatusID = @StatusID
                  AND CompanyID = @CompanyID
                  AND CreatedBy = @CreatedOrModifiedBy
                  AND CreatedDate >= DATEADD(SECOND, -5, GETDATE())
                   AND (
                   @oldStatusId != @StatusID
                  OR Comment = @StatusComment
                )
              )
      BEGIN
       INSERT INTO RequirementStatusCommentTxn(RequirementID, StatusID, Comment, CompanyID, CreatedBy, CreatedDate)
       VALUES (@RequirementID, @StatusID, @StatusComment, @CompanyID, @CreatedOrModifiedBy, GETDATE())
     END
END
     
  
     
  END       
  
 END  
 -------------------------------------  
 -------------------------------------  SourceAbled  
 -------------------------------------  
 ELSE IF EXISTS(SELECT 1 FROM TalentArbor.dbo.RequirementMaster  WITH (NOLOCK) WHERE LinkID = @LinkID)  
 BEGIN  
 Select @StatusID = StatusID from TalentArbor.dbo.StatusMaster Where StatusName = 'Closed'  
 SELECT @RequirementID =  RequirementID  FROM TalentArbor.dbo.RequirementMaster  WITH (NOLOCK) WHERE LinkID = @LinkID  
   
 IF @StatusID  > 0 and @RequirementID > 0   
  BEGIN  
   IF NOT EXISTS (SELECT 1 FROM TalentArbor.dbo.RequirementStatusTxn  WITH (NOLOCK) WHERE RequirementID = @RequirementID)  
     BEGIN  
     INSERT INTO  TalentArbor.dbo.RequirementStatusTxn (StatusID, ModifiedStatusDate,RequirementID,CompanyID )  
      VALUES(@StatusID, GETDATE(),@RequirementID,@CompanyID )  
       
     IF(len(@StatusComment)<=0 OR @StatusComment IS NULL)  
      BEGIN  
       INSERT INTO TalentArbor.dbo.RequirementStatusCommentTxn(RequirementID,StatusID,Comment,CompanyID,CreatedBy,CreatedDate)  
       VALUES(@RequirementID,@StatusID,'--',@CompanyID,@CreatedOrModifiedBy,GETDATE())  
      END  
  
     INSERT INTO TalentArbor.dbo.RequirementDates(RequirementID,CreatedDate,ModifiedDate,ReOpenDate,CompanyID)  
      VALUES(@RequirementID, GETDATE(),GETDATE(), NULL,@CompanyID )  
    END  
   ELSE  
    BEGIN  
       -------------  Select * from StatusMAster  
     
     IF (@StatusID IN (1, 11))  
      BEGIN  
       SET @ReOpenDate = GETDATE()  
      END  
     ELSE  
      BEGIN  
       SET @ReOpenDate = null  
      END  
     
     SELECT @oldStatusId= StatusID FROM TalentArbor.dbo.RequirementStatusTxn WHERE RequirementID = @RequirementID -- Added By Sweta Rana - 3 may 2023  
     IF ((@StatusID IN (1, 11)))  
      BEGIN  
       IF  EXISTS (SELECT 1 FROM TalentArbor.dbo.RequirementDates  WITH (NOLOCK) WHERE RequirementID = @RequirementID)  
        BEGIN  
         UPDATE TalentArbor.dbo.RequirementDates   
         SET ReOpenDate = @ReOpenDate  
         ,CompanyID=@CompanyID  
         ,ModifiedDate = GETDATE()   
         WHERE RequirementID = @RequirementID  
        END   
      END  
     ELSE  
      BEGIN  
        UPDATE  TalentArbor.dbo.REQUIREMENTDATES   
        SET ModifiedDate = GETDATE()  
         ,CompanyID=@CompanyID   
        WHERE RequirementID = @RequirementID  
      END  
    UPDATE TalentArbor.dbo.RequirementStatusTxn    
     SET ModifiedStatusDate = GETDATE()    
     ,StatusID = @StatusID  
     ,CompanyID=@CompanyID  
    WHERE RequirementID = @RequirementID   
   END  
      
  -- IF(@RequirementID>0 AND @oldStatusId <> @StatusID)  
  -- BEGIN   
  --   INSERT INTO TalentArbor.dbo.RequirementStatusCommentTxn(RequirementID,StatusID,Comment,CompanyID,CreatedBy,CreatedDate)  
  --   VALUES(@RequirementID,@StatusID,@StatusComment,@CompanyID,@CreatedOrModifiedBy,GETDATE())  
  -- END  
  --Else  
  -- BEGIN  
  --  INSERT INTO TalentArbor.dbo.RequirementStatusCommentTxn(RequirementID,StatusID,Comment,CompanyID,CreatedBy,CreatedDate)  
  --   VALUES(@RequirementID,@StatusID,@StatusComment,@CompanyID,@CreatedOrModifiedBy,GETDATE())  
  -- END  
   IF (
       @RequirementID > 0 AND
      (
        @oldStatusId != @StatusID
        OR (@StatusComment IS NOT NULL AND LEN(@StatusComment) > 0)
      ))
  BEGIN
     IF NOT EXISTS (
             SELECT 1 FROM RequirementStatusCommentTxn
                 WHERE RequirementID = @RequirementID
                  AND StatusID = @StatusID
                  AND CompanyID = @CompanyID
                  AND CreatedBy = @CreatedOrModifiedBy
                  AND CreatedDate >= DATEADD(SECOND, -5, GETDATE())
                   AND (
                   @oldStatusId != @StatusID
                  OR Comment = @StatusComment
                )
              )
      BEGIN
       INSERT INTO RequirementStatusCommentTxn(RequirementID, StatusID, Comment, CompanyID, CreatedBy, CreatedDate)
       VALUES (@RequirementID, @StatusID, @StatusComment, @CompanyID, @CreatedOrModifiedBy, GETDATE())
     END
END
     
  
      
  END    
 END  
 END TRY         
 BEGIN CATCH  
    EXEC dbo.uspErrorHandling   
 END CATCH;  
END

GO

