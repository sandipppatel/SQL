
CREATE PROCEDURE [Usp_SC_Candidate_Flags] 

-- =============================================
-- Author		 : Suchit Khunt
-- Create date	 : 16-04-2023
-- Description	 : Insert/update Candidate Flags
-- Replicated From : Usp_SC_Candidate_Flags
-- =============================================



(@CandidateID INT          = 0,
 @FlagIDs     VARCHAR(MAX) = NULL,
 @Comment     VARCHAR(MAX) = NULL)
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @min INT;
             DECLARE @max INT;
             DECLARE @FlagID INT;
             DECLARE @tblFlagType TABLE
             (rowId  INT,
              FlagID INT
             );
             INSERT INTO @tblFlagType
                    SELECT *
                    FROM dbo.split(@FlagIDs, ',');
             DELETE FROM @tblFlagType
             WHERE FlagID = 0
                   OR FlagID IS NULL;
             SELECT @min = MIN(rowid),
                    @max = MAX(rowid)
             FROM @tblFlagType;
    
             --SELECT @max = MAX(rowid)
             --FROM @tblFlagType

             DELETE FROM CandidateFlag
             WHERE CandidateID = @CandidateID
                   --AND FlagID <> 12 --added by nikita -for RCI flag we are not displaying UI & handled in background so need to delete/update this flag 
                   AND FlagID NOT IN
             (
                 SELECT FlagID
                 FROM @tblFlagType
             );
             WHILE(@min <= @max)
                 BEGIN
                     SELECT @FlagID = FlagID
                     FROM @tblFlagType
                     WHERE rowId = @min;
                     IF NOT EXISTS
                     (
                         SELECT *
                         FROM CandidateFlag WITH (Nolock)
                         WHERE FlagID = @FlagID
                               AND CandidateID = @CandidateID
                     )
                         BEGIN
                             INSERT INTO CandidateFlag
                             (CandidateID,
                              FlagID,
                              Comment
                             )
                                    SELECT @CandidateID,
                                           @FlagID,
                                           ISNULL(@Comment, NULL);
                         END;
                     UPDATE CandidateFlag
                       SET
                           Comment = @Comment
                     WHERE CandidateID = @CandidateID
                           AND FlagID IN(2, 3, 5, 8, 9, 10, 11);                    
                     SET @min = @min + 1;
                 END;
             SELECT 0 AS SUCCESS;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

