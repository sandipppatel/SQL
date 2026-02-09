CREATE PROCEDURE [Beta_Usp_App_IU_CandidateTotalExperience]
-- =============================================
	-- Author       : SURBHI YADAV
	-- Create date	: 2/10/2021
	-- Description	: Insert/update Job Preferences
	-- Parameters	: Exec [Beta_Usp_App_IU_CandidateTotalExperience] 1243163 , 1.50,'djchdjhcdc'
-- =============================================
@CandidateID   INT           = 0,
@TotalYears    NUMERIC(5, 2)  = 0.0,
@Notes         VARCHAR(MAX)  = ''



AS
     BEGIN
         BEGIN TRY
		 DECLARE @ExperiencesID INT = 0;
		 DECLARE @ResumeID INT = 0

		 IF @Notes IS NULL OR @Notes = ''
			BEGIN
				SET @Notes = '';
			END;
		IF @TotalYears IS NULL
			BEGIN
				SET @TotalYears = 0.0;
			END;

				 --SELECT @ExperiencesID = RE.ExperiencesID from [ResumeExperiences] RE WITH (NOLOCK)
					--LEFT JOIN  [CandidateResume] CR WITH (NOLOCK) ON RE.ResumeID = CR.ResumeID
					-- where CR.CandidateID  =  @CandidateID

				IF @CandidateID > 0
                 BEGIN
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
                         FROM ResumeExperiences RE WITH (NOLOCK)
                         WHERE RE.ResumeID = @ResumeID
                     )
                         BEGIN
                             INSERT INTO ResumeExperiences(ResumeID)
                             VALUES(@ResumeID);
                             SET @ExperiencesID = IDENT_CURRENT('ResumeExperiences');
                         END;
                     ELSE
                         BEGIN
                             SET @ExperiencesID =
                             (
                                 SELECT TOP 1 ExperiencesID
                                 FROM ResumeExperiences WITH (NOLOCK)
                                 WHERE ResumeID = @ResumeID
                             );
                         END;
					END
             
				IF  (@TotalYears > 0.0 OR @Notes <> '')
                         BEGIN  IF NOT EXISTS
                             (
                                 SELECT 1
                                 FROM ExperienceDetail WITH (NOLOCK)
                                 WHERE ExperiencesID = @ExperiencesID
                             )
                               BEGIN
                            
                                 
                                     INSERT INTO ExperienceDetail
                                     (TotalYears,
                                      Notes,
									  ExperiencesID 
                                     )
                                     VALUES
                                     (@TotalYears,
                                      @Notes,
									  @ExperiencesID
                                     );
                                 END
                             ELSE
                                 BEGIN
                                     UPDATE ExperienceDetail
                                       SET
                                           TotalYears = @TotalYears,
                                           --USExperience = @USExperience,
                                           Notes = @Notes
                                     WHERE ExperiencesID = @ExperiencesID;
                                 END;
                        END;
                   
                     SELECT *, DBO.Udf_GetCandidateProfileProgress(@CandidateID) AS ProfileProgress
                     FROM DBO.UDF_GetSPStatusAndMessage(1, 17);
                 --END;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             
             EXEC dbo.uspErrorHandling;
             SELECT *, DBO.Udf_GetCandidateProfileProgress(@CandidateID) AS ProfileProgress
             FROM DBO.UDF_GetSPStatusAndMessage(0, 165);
         END CATCH;
     END;

GO

