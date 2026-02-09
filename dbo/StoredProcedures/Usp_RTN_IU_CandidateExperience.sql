-- =============================================
CREATE PROCEDURE [Usp_RTN_IU_CandidateExperience]

/*
Author		: Sandip Patel
Created On	: 09/01/2018
Description	: Update the candidate Experience.
Parameters	:
			EXEC  [dbo].[Usp_RTN_IU_CandidateExperience]
		              @CandidateID = 1241130,
				    @TotalYears = 2 ,
				    @USExperience = 1,
				    @Notes = null,
				    @MinSalary = 12412 ,
				    @MaxSalary = 214200, 
				    @IsNegotiable = 0,
				    @PayRateTypeID = 3,
				    @IsDelete = 1

*/

-- Add the parameters for the stored procedure here		
@CandidateID   INT           = 0,
@TotalYears    NUMERIC(5, 2)  = 0.0,
@USExperience  NUMERIC(5, 2)  = 0.0,
@Notes         VARCHAR(MAX)  = '',
@MinSalary     NUMERIC(9, 2)  = 0.0,
@MaxSalary     NUMERIC(9, 2)  = 0.0,
@IsNegotiable  BIT           = 0,
@PayRateTypeID INT           = 0
AS
     BEGIN
         BEGIN TRY
             BEGIN TRANSACTION;
             -- SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
             DECLARE @ResumeID INT= 0, @ExperiencesID INT;
             IF @Notes IS NULL
                OR @Notes = ''
                 BEGIN
                     SET @Notes = '';
                 END;
             IF @TotalYears IS NULL
                 BEGIN
                     SET @TotalYears = 0.0;
                 END;
             IF @USExperience IS NULL
                 BEGIN
                     SET @USExperience = 0.0;
                 END;
             IF(@CandidateID > 0)
                 IF(NOT EXISTS
                   (
                       SELECT 1
                       FROM [CandidateSalary] WITH (NOLOCK)
                       WHERE CandidateID = @CandidateID
                   ))
                     BEGIN
                         IF(@PayRateTypeID != 0)
                           OR (@IsNegotiable = 1)
                             BEGIN
                                 INSERT INTO [dbo].[CandidateSalary]
                                 (MinSalary,
                                  MaxSalary,
                                  IsNegotiable,
                                  PayRateTypeID,
                                  CandidateID
                                 )
                                 VALUES
                                 (@MinSalary,
                                  @MaxSalary,
                                  @IsNegotiable,
                                  @PayRateTypeID,
                                  @CandidateID
                                 );
                             END;
                     END;
                 ELSE
                     BEGIN
                         IF(@PayRateTypeID != 0)
                           OR (@IsNegotiable = 1)
                             BEGIN
                                 UPDATE [dbo].[CandidateSalary]
                                   SET
                                       MinSalary = @MinSalary,
                                       MaxSalary = @MaxSalary,
                                       IsNegotiable = @IsNegotiable,
                                       PayRateTypeID = @PayRateTypeID
                                 --,CandidateID=@CandidateID
                                 WHERE CandidateID = @CandidateID;
                             END;
                         ELSE
                             BEGIN
                                 DELETE [dbo].[CandidateSalary]
                                 WHERE CandidateID = @CandidateID;
                             END;
                     END;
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
                     IF @ExperiencesID > 0
                        AND (@TotalYears > 0.0
                             OR @USExperience > 0.0
                             OR @Notes <> '-')
                         BEGIN
                             IF NOT EXISTS
                             (
                                 SELECT 1
                                 FROM ExperienceDetail WITH (NOLOCK)
                                 WHERE ExperiencesID = @ExperiencesID
                             )
                                 BEGIN
                                     INSERT INTO ExperienceDetail
                                     (TotalYears,
                                      USExperience,
                                      Notes,
                                      ExperiencesID
                                     )
                                     VALUES
                                     (@TotalYears,
                                      @USExperience,
                                      @Notes,
                                      @ExperiencesID
                                     );
                                 END;
                             ELSE
                                 BEGIN
                                     UPDATE ExperienceDetail
                                       SET
                                           TotalYears = @TotalYears,
                                           USExperience = @USExperience,
                                           Notes = @Notes
                                     WHERE ExperiencesID = @ExperiencesID;
                                 END;
                         END;
                     ELSE
                     IF @ExperiencesID > 0
                        AND (@TotalYears = 0.0
                             AND @USExperience = 0.0)
                         BEGIN
                             DELETE FROM ExperienceDetail
                             WHERE ExperiencesID = @ExperiencesID;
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

