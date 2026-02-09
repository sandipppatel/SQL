

CREATE PROCEDURE [Usp_RTN_IU_CandidateSkill]
/*
Author		  : Sandip Patel
Created On	  : 08/01/2018
Description	  : Update the candidate Skills.
Parameters	  :EXEC  [dbo].[Usp_RTN_IU_CandidateSkill]
		              @CandidateID = 1241130,
				    @SkillID = 74349 ,
				    @SkillName = 'SqlDev',
				    @SkillLevelID = 2,
				    @YearsUsed = 3.0 ,
				    @LastUsed = 2012, 
				    @IsDelete = 1	
*/-- =============================================
--Change History
--Sr,No         Name               Date              CAB ID/Reason                       Changes 
-- 1)         Sunil Jadhav       05 oct 2023    Ai module Skill detail Prority level    Added A loop and calling a SP to update Priority level in SkillDetailPriorityLevelTable 
-- =============================================	
--DECLARE 
@CandidateID  INT           = 0, --1261490,
@SkillID      INT           = 0, --23605,
@SkillName    VARCHAR(1000) = NULL, --'Mobile App',
@SkillLevelID INT           = 0, --2,
@YearsUsed    NUMERIC(5, 2)  = 0.0, --50.11,
@LastUsed     INT           = 0, --2017,
@IsDelete     BIT           = 0 --1
AS
     BEGIN
         BEGIN TRY
             BEGIN TRANSACTION;
             -- SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
             DECLARE @ResumeID INT= 0, @SkillsID INT= 0, @SkillDetailID INT= 0;
             IF @CandidateID > 0
                AND (@SkillName != '-'
                     AND @SkillName != ''
                     AND @SkillName IS NOT NULL)
                 BEGIN
                     IF NOT EXISTS
                     (
                         SELECT 1
                         FROM SkillMaster
                         WHERE SkillID = @SkillID
                     )
                         BEGIN
                             INSERT INTO SkillMaster(SkillName)
                         VALUES(@SkillName);
                             SET @SkillID = IDENT_CURRENT('SkillMaster');
                         END;
                     IF NOT EXISTS
                     (
                         SELECT 1
                         FROM CandidateResume WITH (NOLOCK)
                         WHERE CandidateID = @CandidateID
                     )
                         BEGIN
                             INSERT INTO DBO.CandidateResume
                             (CreatedDate,
                              CandidateID
                             )
                             VALUES
                             (GETDATE(),
                              @CandidateID
                             );
                             SET @ResumeID = IDENT_CURRENT('CandidateResume');
                         END;
                     ELSE
                         BEGIN
                             SET @ResumeID =
                             (
                                 SELECT TOP 1 ResumeID
                                 FROM CandidateResume WITH (NOLOCK)
                                 WHERE CandidateID = @CandidateID
                             );
                         END;
                     IF @ResumeID > 0
                        AND NOT EXISTS
                     (
                         SELECT 1
                         FROM ResumeSkills WITH (NOLOCK)
                         WHERE ResumeID = @ResumeID
                     )
                         BEGIN
                             INSERT INTO ResumeSkills(ResumeID)
                         VALUES(@ResumeID);
                             SET @SkillsID = IDENT_CURRENT('ResumeSkills');
                         END;
                     ELSE
                         BEGIN
                             SET @SkillsID =
                             (
                                 SELECT TOP 1 SkillsID
                                 FROM ResumeSkills WITH (NOLOCK)
                                 WHERE ResumeID = @ResumeID
                             );
                         END;
                     IF @SkillsID > 0
                        AND @IsDelete = 0
                         BEGIN
          DECLARE @PriorityLevel INT =0
                             IF NOT EXISTS
                             (
                                 SELECT 1
                                 FROM SkillDetail WITH (NOLOCK)
                                 WHERE SkillsID = @SkillsID
                                       AND SkillID = @SkillID
                             )
                                 BEGIN
        
                                     INSERT INTO SkillDetail
                                     (SkillsID,
                                      SkillID,
                                      SkillLevelID,
                                      LastUsed,
                                      YearsUsed
                                     )
                                     VALUES
                                     (@SkillsID,
                                      @SkillID,
                                      @SkillLevelID,
                                      @LastUsed,
                                      @YearsUsed
                                     );

								SET @SkillDetailID   =IDENT_CURRENT('SkillDetail')

								SET @PriorityLevel =( SELECT Max (PriorityLevel)+ 1 FROM SkillDetailPriorityLevel WITH (NOLOCK) 
                    					WHERE SkillDetailID in (SELECT SkillDetailID FROM SkillDetail WITH (NOLOCK) WHERE  SkillsID=@SkillsID))

								IF @PriorityLevel IS NULL 
										BEGIN 
										SET @PriorityLevel =1
										END 
                             
                    				IF(@SkillDetailID <> 0)
                    				BEGIN
                    					EXEC USP_AI_IU_SkillDetailPriorityLevel @SkillDetailID, @PriorityLevel, 2600
                    				END

                                 END;
                             ELSE
                                 BEGIN
                                     UPDATE SkillDetail
                                       SET
                                           SkillLevelID = @SkillLevelID,
                                           LastUsed = @LastUsed,
                                           YearsUsed = @YearsUsed
                                     WHERE SkillsID = @SkillsID
                                           AND SkillID = @SkillID;

                          SET @SkillDetailID=(SELECT SkillDetailID FROM SkillDetail WITH (NOLOCK) WHERE  SkillsID=@SkillsID AND SkillID = @SkillID )
						   
								SET @PriorityLevel =( SELECT Max (PriorityLevel)+ 1 FROM SkillDetailPriorityLevel WITH (NOLOCK) 
                    					WHERE SkillDetailID in (SELECT SkillDetailID FROM SkillDetail WITH (NOLOCK) WHERE  SkillsID=@SkillsID))

								IF @PriorityLevel IS NULL 
										BEGIN 
										SET @PriorityLevel =1
										END 
                             
                    				IF(@SkillDetailID <> 0)
                    				BEGIN
                    					EXEC USP_AI_IU_SkillDetailPriorityLevel @SkillDetailID, @PriorityLevel, 2600
                    				END

                                 END;
                         END;
                     ELSE
                     IF @SkillsID > 0
                        AND @IsDelete = 1
                         BEGIN
                             SELECT @SkillDetailID = SD.SkillDetailID,
                                    @SkillsID = SD.SkillsID
                             FROM CandidateResume CR WITH (NOLOCK)
                                  INNER JOIN ResumeSkills RS WITH (NOLOCK) ON RS.ResumeID = CR.ResumeID
                                  INNER JOIN SkillDetail SD WITH (NOLOCK) ON SD.SkillsID = RS.SkillsID
                                  INNER JOIN SkillMaster SM WITH (NOLOCK) ON SD.SkillID = SM.SkillID
                             WHERE CR.CandidateID = @CandidateID
                                   AND SD.SkillID = @SkillID;
                             --SELECT 'delete',
                             --       SkillsID = @SkillsID,
                             --       SkillID = @SkillID,
                             --       SkillDetailID = @SkillDetailID;

         DELETE FROM SkillDetailPriorityLevel WHERE SkillDetailID = @SkillDetailID ; 

                             DELETE FROM SkillDetail
                             WHERE SkillsID = @SkillsID
                                   AND SkillID = @SkillID
                                   AND SkillDetailID = @SkillDetailID;
                         END;
                 END;
             ELSE
                 BEGIN
                     SELECT *, DBO.Udf_GetCandidateProfileProgress(@CandidateID) AS ProfileProgress
                     FROM DBO.UDF_GetSPStatusAndMessage(0, 165);
                 END;
             COMMIT TRANSACTION;
             IF @@TRANCOUNT = 0
                 BEGIN
                     SELECT *, DBO.Udf_GetCandidateProfileProgress(@CandidateID) AS ProfileProgress
                     FROM DBO.UDF_GetSPStatusAndMessage(1, 17);
                 END;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 BEGIN
                     ROLLBACK TRANSACTION;
                 END;
             EXEC dbo.uspErrorHandling;
             SELECT *, DBO.Udf_GetCandidateProfileProgress(@CandidateID) AS ProfileProgress
             FROM DBO.UDF_GetSPStatusAndMessage(0, 165);
         END CATCH;
     END;

GO

