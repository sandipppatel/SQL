CREATE PROCEDURE [Beta_usp_GetAll_SurveyOfferedAnswer_ActionWise_V2]
@SurveyTypeMasterId INT=NULL, @SurveyMasterId INT=NULL, @SurveySectionMasterId INT=NULL, @CompanyID TINYINT=1
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;
        IF @SurveyTypeMasterId IS NULL
           OR @SurveyTypeMasterId = 0
            BEGIN
                SET @SurveyTypeMasterId = NULL;
            END
        IF @SurveyMasterId IS NULL
           OR @SurveyMasterId = 0
            BEGIN
                SET @SurveyMasterId = NULL;
            END
        IF @CompanyID IS NULL
           OR @CompanyID = 0
            BEGIN
                SET @CompanyID = 1;
            END
        SELECT   SQM.CompanyID,
                 ssm.SurveySectionMasterId,
                 ssm.SectionName,
                 SQM.SurveyQuestionMasterID,
                 SQM.QuestionText,
                 SAM.SurveyAnswerMasterID,
                 SAM.AnswerText,
                 SIT.SurveyInputTypeName,
                 sm.SurveyMasterId,
                 sm.Name AS SurveyTitle
        FROM     dbo.SurveyQuestionMaster AS SQM WITH (NOLOCK)
                 INNER JOIN
                 SurveySectionMaster AS ssm WITH (NOLOCK)
                 ON sqm.SurveySectionMasterId = ssm.SurveySectionMasterId
                 LEFT OUTER JOIN
                 dbo.SurveyAnswerMaster AS SAM WITH (NOLOCK)
                 ON SAM.SurveyQuestionMasterID = SQM.SurveyQuestionMasterID
                 INNER JOIN
                 dbo.SurveyInputTypes AS SIT WITH (NOLOCK)
                 ON SIT.SurveyInputTypeID = SQM.SurveyInputTypeID
                 INNER JOIN
                 SurveyMaster AS sm WITH (NOLOCK)
                 ON sm.SurveyMasterId = ssm.SurveyMasterID
                 INNER JOIN
                 SurveyTypeMaster AS stm WITH (NOLOCK)
                 ON sm.SurveyTypeMasterId = stm.SurveyTypeMasterId
        WHERE    SQM.CompanyID = @CompanyID
                 AND ((@SurveyTypeMasterId IS NOT NULL
                       AND stm.SurveyTypeMasterId = @SurveyTypeMasterId)
                      OR (@SurveyTypeMasterId IS NULL
                          AND 1 = 1))
                 AND ((@SurveyMasterId IS NOT NULL
                       AND sm.SurveyMasterId = @SurveyMasterId)
                      OR (@SurveyMasterId IS NULL
                          AND 1 = 1))
                 AND SQM.IsActive = 1
        ORDER BY SQM.SurveyQuestionMasterID ASC
        OPTION (RECOMPILE);
    END TRY
    BEGIN CATCH
        EXECUTE dbo.Usperrorhandling ;
    END CATCH
END

GO

