
CREATE PROCEDURE [dbo].[Beta_usp_IU_RequirementStatusTxn]           
 --=============================================          
 -- Author :HARESH KYADA           
 -- Create date : 09/13/2017          
 -- Description : Insert/update RequirementStatusTxn          
 -- Exec [usp_IU_RequirementStatusTxn] 2, 28416          
           
 -- Updated by : Hrishikesh Nangare          
 -- Updated Date : 30 Oct 2024          
 -- Description : added functionality to insert reason to reject    
 -- updated by chaitali shinde 13/6/2025 added check to avoid duplicates records in RequirementStatusCommentTxn table  
 --============================================= */          
          
@StatusID int = 0          
,@RequirementID int = 0          
,@ReasonToReject VARCHAR(100) = NULL          
,@JobTitle VARCHAR(100) = NULL          
,@JobTypeId INT = 0          
,@CompanyID TINYINT=NULL          
,@StatusComment  VARCHAR(500) = null          
,@CreatedOrModifiedBy INT=0          
,@IsFeedback BIT = 1           
AS          
BEGIN          
 BEGIN TRY          
 SET NOCOUNT ON;          
          
 DECLARE @CRID INT= 0, @JSID INT= 0;           
           
 IF @StatusID <> 0          
  BEGIN          
   IF NOT EXISTS (SELECT 1 FROM RequirementStatusTxn  WITH (NOLOCK) WHERE RequirementID = @RequirementID)          
     BEGIN          
     INSERT INTO  RequirementStatusTxn (StatusID, ModifiedStatusDate,RequirementID,CompanyID )          
      VALUES(@StatusID, GETDATE(),@RequirementID,@CompanyID )          
               
     IF(len(@StatusComment)<=0 OR @StatusComment IS NULL)          
      BEGIN          
       INSERT INTO RequirementStatusCommentTxn(RequirementID,StatusID,Comment,CompanyID,CreatedBy,CreatedDate)          
       VALUES(@RequirementID,@StatusID,'--',@CompanyID,@CreatedOrModifiedBy,GETDATE())          
      END          
          
     INSERT INTO RequirementDates(RequirementID,CreatedDate,ModifiedDate,ReOpenDate,CompanyID)          
      VALUES(@RequirementID, GETDATE(),GETDATE(), NULL,@CompanyID )          
               
     -- Added by Hrishikesh for reason to reject           
     SET @JSID = @StatusID;            
     IF @StatusID = 1            
      BEGIN            
       SET @JSID = 3;            
      END;            
     ELSE IF @StatusID = 2            
      BEGIN            
       SET @JSID = 5;            
      END;            
     ELSE IF @StatusID = 3            
      BEGIN            
       SET @JSID = 6;            
      END;          
     ELSE IF @StatusID = 4            
      BEGIN            
       SET @JSID = 1;            
      END;            
     ELSE IF @StatusID = 5            
      BEGIN            
       SET @JSID = 2;            
      END;            
     ELSE IF @StatusID = 6            
      BEGIN            
       SET @JSID = 4;            
      END;            
       ELSE  
   BEGIN  
    Select top 1 @JSID = JobStatusID From CommunityJobStatusMaster cjs with (nolock)   
  inner join StatusMaster sm with (nolock) on trim(cjs.JobStatusText)= trim(sm.StatusName)  
  where StatusID = @StatusID;  
   END  
     
  
     IF NOT EXISTS            
                    (            
                        SELECT 1            
                        FROM RequirementCommunityTxn WITH (NOLOCK)            
                        WHERE RequirementID = @RequirementID            
                    )            
                        BEGIN            
                            DECLARE @CRI INT= 0;            
          
                            INSERT INTO [dbo].[CommunityRequest]            
                            ([CommunityRequestTypeID],            
                            [RequestedBy],            
                            [RequestedDate],            
                            [Description]            
                            )            
                            VALUES            
                            (1, --hiring request            
                            (            
                                SELECT TOP 1 CommunityMemberID            
                                FROM CommunityMemberMaster WITH (NOLOCK)            
                                WHERE Email =            
                                (            
                                    SELECT UserEmail            
                                    FROM UserMaster WITH (NOLOCK)            
                                    WHERE UserID =            
                                    (            
                                        SELECT CreatedBy            
      FROM RequirementMaster WITH (NOLOCK)            
                                        WHERE RequirementID = @RequirementID            
                                    )            
                     )            
                            ),            
                            GETDATE(),            
                            (            
                                SELECT CAST(RequirementJobDescription AS VARCHAR(1000))            
                                FROM RequirementMaster WITH (NOLOCK)            
                                WHERE RequirementID = @RequirementID            
                            )            
                           );            
          
                            SET @CRI = IDENT_CURRENT('CommunityRequest');            
          
                            IF NOT EXISTS            
                            (            
                                SELECT 1            
                                FROM RequirementCommunityTxn WITH (NOLOCK)            
                                WHERE RequirementID = @RequirementID            
                            )            
                                BEGIN            
                                    INSERT INTO RequirementCommunityTxn            
                                    (RequirementID,            
                                    CommunityRequestID,            
                                    JobStatusID,            
                                    Comment            
                                    )            
                                    VALUES            
                                    (@RequirementID,            
                                    @CRI,            
                                    @JSID,            
                                    @ReasonToReject            
                                    );            
                                END;          
                  
       INSERT INTO CommunityRequestDetail            
       (          
        CommunityRequestID,            
        CommunityJobTitleID,            
        CommunityJobTitleName,            
        CommunityLocationID,            
        Duration,            
        MentorId,            
        JobTypeID,            
        CategoryID            
                            )            
                            VALUES            
                            (          
        @CRI,            
        NULL,            
        @JobTitle,            
        NULL,            
        NULL,            
        NULL,            
        @JobTypeId,            
        NULL            
                            );            
                        END;                     
          
     IF EXISTS (SELECT 1 FROM RequirementCommunityTxn WITH (NOLOCK) WHERE RequirementID = @RequirementID)            
                    BEGIN            
                        SET @CRID =            
                        (            
                            SELECT TOP 1 CommunityRequestID FROM RequirementCommunityTxn WITH (NOLOCK)            
                            WHERE RequirementID = @RequirementID            
                            ORDER BY 1 DESC            
                        );            
          
                        UPDATE RequirementCommunityTxn            
                        SET            
                        --CommunityRequestID = @CRID,            
                            JobStatusID = @JSID,            
                            Comment = @ReasonToReject            
                        WHERE RequirementID = @RequirementID;            
                                   
     IF(@JobTitle <> ''            
                        AND @JobTitle IS NOT NULL)            
                        AND @JobTypeID > 0            
                            BEGIN            
                                UPDATE [dbo].[CommunityRequestDetail]            
                                SET            
        [CommunityJobTitleName] = @JobTitle,            
                                [JobTypeID] = @JobTypeID            
                  WHERE CommunityRequestID = @CRID;            
                            END;           
          
                        IF @StatusID = 6            
                            BEGIN            
                                UPDATE CommunityRequest            
                                SET            
                                    IsApprove = 0            
                                WHERE CommunityRequestID = @CRI;            
                            END;            
                        ELSE            
                        IF @StatusID = 1            
                            BEGIN            
                                UPDATE CommunityRequest            
                                SET   IsApprove = 1            
                                WHERE CommunityRequestID = @CRI;            
                            END;            
                    END;            
     --end          
    END          
   ELSE          
    BEGIN          
     DECLARE @oldStatusId INT =0, @ReOpenDate DATETIME  -------------  Select * from StatusMAster          
             
     IF (@StatusID IN (1, 11))          
      BEGIN          
       SET @ReOpenDate = GETDATE()          
      END          
     ELSE          
      BEGIN          
       SET @ReOpenDate = null          
      END          
             
     SELECT @oldStatusId= StatusID FROM RequirementStatusTxn WHERE RequirementID = @RequirementID -- Added By Sweta Rana - 3 may 2023          
     IF ((@StatusID IN (1, 11)))          
      BEGIN          
       IF  EXISTS (SELECT 1 FROM RequirementDates  WITH (NOLOCK) WHERE RequirementID = @RequirementID)          
        BEGIN          
         UPDATE RequirementDates           
         SET ReOpenDate = @ReOpenDate      
         ,ModifiedDate = GETDATE()           
         WHERE RequirementID = @RequirementID          
        END           
      END          
     ELSE          
      BEGIN          
        UPDATE  REQUIREMENTDATES           
        SET ModifiedDate = GETDATE()       
        WHERE RequirementID = @RequirementID          
      END          
          
     UPDATE RequirementStatusTxn            
      SET ModifiedStatusDate = GETDATE()            
      ,StatusID = @StatusID    
     WHERE RequirementID = @RequirementID           
          
     -- Added by Hrishikesh for reason to reject           
     SET @JSID = @StatusID;            
     IF @StatusID = 4            
      BEGIN            
       SET @JSID = 1;            
      END;            
     else IF @StatusID = 5            
      BEGIN            
       SET @JSID = 2;            
      END;            
     else IF @StatusID = 6            
      BEGIN            
       SET @JSID = 4;            
      END;            
     else IF @StatusID = 1            
      BEGIN            
       SET @JSID = 3;            
      END;            
     else IF @StatusID = 2            
      BEGIN            
       SET @JSID = 5;            
      END;            
     else IF @StatusID = 3            
      BEGIN            
       SET @JSID = 6;            
      END;           
      ELSE  
   BEGIN  
    Select top 1 @JSID = JobStatusID From CommunityJobStatusMaster cjs with (nolock)   
  inner join StatusMaster sm with (nolock) on trim(cjs.JobStatusText)= trim(sm.StatusName)  
  where StatusID = @StatusID;  
   END  
     IF EXISTS            
     (            
      SELECT 1            
      FROM RequirementCommunityTxn WITH (NOLOCK)            
      WHERE RequirementID = @RequirementID            
     )            
     BEGIN            
      SET @CRID =            
      (            
       SELECT TOP 1 CommunityRequestID            
       FROM RequirementCommunityTxn WITH (NOLOCK)            
       WHERE RequirementID = @RequirementID            
       ORDER BY 1 DESC            
      );            
      IF @StatusID = 6            
       BEGIN            
        UPDATE RequirementCommunityTxn            
        SET            
         JobStatusID = @JSID,            
         Comment = @ReasonToReject            
        WHERE RequirementID = @RequirementID;            
       END;            
      ELSE            
       BEGIN            
        UPDATE RequirementCommunityTxn            
        SET            
         JobStatusID = @JSID,      
   Comment = @ReasonToReject       
        WHERE RequirementID = @RequirementID;            
       END;            
          
      IF(@JobTitle <> ''            
      AND @JobTitle IS NOT NULL)            
      AND @JobTypeID > 0            
       BEGIN            
        UPDATE [dbo].[CommunityRequestDetail]            
        SET            
         [CommunityJobTitleName] = @JobTitle,            
         [JobTypeID] = @JobTypeID            
        WHERE CommunityRequestID = @CRID;            
       END;            
          
       IF @StatusID = 6            
        BEGIN            
         UPDATE CommunityRequest            
         SET            
          IsApprove = 0            
         WHERE CommunityRequestID = @CRID;            
        END;            
       ELSE       
       IF @StatusID = 1            
        BEGIN            
         UPDATE CommunityRequest            
         SET            
          IsApprove = 1            
         WHERE CommunityRequestID = @CRID;            
        END;            
      END;         
  ELSE       
  BEGIN      
   INSERT INTO [dbo].[CommunityRequest]          
                            ([CommunityRequestTypeID],          
                            [RequestedBy],          
                            [RequestedDate],          
                            [Description]          
                            )          
                            VALUES          
                            (1, --hiring request          
                            @CreatedOrModifiedBy,          
                            GETDATE(),          
                            (          
                                SELECT CAST(RequirementJobDescription AS VARCHAR(1000))          
                                FROM RequirementMaster WITH (NOLOCK)          
                                WHERE RequirementID = @RequirementID          
                            )          
                           );          
        
                            SET @CRI = IDENT_CURRENT('CommunityRequest');        
      
             
       INSERT INTO RequirementCommunityTxn          
                                    (RequirementID,          
                                    CommunityRequestID,          
                                    JobStatusID,          
                                    Comment          
                                    )          
                                    VALUES          
                                    (@RequirementID,          
                                    @CRI,          
                                    @JSID,          
                                    @ReasonToReject          
                                    );       
  END      
     --end          
    END          
          
   ---- Added By Sweta Rana - 3 may 2023          
   --IF(@RequirementID>0 AND @oldStatusId!=@StatusID)          
   --BEGIN           
   --  INSERT INTO RequirementStatusCommentTxn(RequirementID,StatusID,Comment,CompanyID,CreatedBy,CreatedDate)          
   --  VALUES(@RequirementID,@StatusID,@StatusComment,@CompanyID,@CreatedOrModifiedBy,GETDATE())          
   --END          
   --ELSE IF(len(@StatusComment)>0 OR @StatusComment IS NOT NULL)          
   --BEGIN          
   -- INSERT INTO RequirementStatusCommentTxn(RequirementID,StatusID,Comment,CompanyID,CreatedBy,CreatedDate)          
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

 
             
   --IF(@StatusComment IS NOT NULL AND @StatusComment<>'')          
   -- BEGIN          
               
   -- END            
             
   ---- Added by Hrishikesh for reason to reject           
   IF @StatusID <> 0 AND @StatusID = 6            
   BEGIN            
    IF @IsFeedback = 1            
                BEGIN            
                    INSERT INTO RequirementFeedbackStatusTxn            
                    (RequirementID,            
                    RequirementFeedbackStatusMasterId,            
                    Comment,            
                    CreatedDate,            
                    CreatedBy,            
                    IsMemberOrUser            
                    )            
                    VALUES            
                    (@RequirementID,            
                    6,            
                    @ReasonToReject,            
                    GETDATE(),            
                    @CreatedOrModifiedBy,            
                    1            
                    );            
                END;                 
   END          
   --end          
  END               
 END TRY                 
    BEGIN CATCH          
    EXEC dbo.uspErrorHandling           
 END CATCH;          
END

GO

