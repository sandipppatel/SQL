CREATE PROCEDURE [dbo].[Beta_usp_GetAll_HiredQuestions]            
--Author  : Srishti Gaur                  
--Modified On : 04/07/2025                  
--Description : Get the questions and fetch answers only if associated with given SelectionID  
@SelectionID INT = 0,              
@SurveyMasterId AS INT = 0,              
@SurveySectionMasterId AS INT = NULL,              
@CompanyID TINYINT = 1            
AS            
BEGIN            
    SET NOCOUNT ON;            

    BEGIN TRY            
        IF @CompanyID IS NULL OR @CompanyID = 0               
            SET @CompanyID = 1;              

        IF @SurveyMasterId IS NULL OR @SurveyMasterId = 0              
            SET @SurveyMasterId = NULL;              

        ;WITH AnswerFilter AS (
            SELECT 
                SRT.SurveyQuestionMasterId,
                SRT.SurveyAnswerMasterId,
                SRT.OtherResponse
            FROM SurveyResponseTxn SRT
            INNER JOIN SurveyResponse SR ON SR.SurveyResponseId = SRT.SurveyResponseId
            INNER JOIN SurveySelectionTxn SST ON SST.SurveyResponseId = SR.SurveyResponseId
            WHERE SST.SelectionID = @SelectionID
        )

        SELECT                
            SQM.CompanyID,                
            ssm.SurveySectionMasterId,               
            ssm.SectionName,              
            SQM.SurveyQuestionMasterID,              
            SQM.QuestionText,              
            CASE 
                WHEN AF.SurveyAnswerMasterId IS NOT NULL THEN SAM.SurveyAnswerMasterID 
                ELSE NULL 
            END AS SurveyAnswerMasterID,
            CASE 
                WHEN AF.SurveyAnswerMasterId IS NOT NULL THEN SAM.AnswerText 
                ELSE NULL 
            END AS AnswerText,
            SIT.SurveyInputTypeName,              
            sm.SurveyMasterId,              
            AF.OtherResponse AS RepliedWithOtherText,              
            AF.SurveyAnswerMasterId AS SurveyAnswerMasterIds      
        FROM dbo.SurveyQuestionMaster SQM WITH(NOLOCK)               
        INNER JOIN SurveySectionMaster ssm WITH(NOLOCK)              
            ON sqm.SurveySectionMasterId = ssm.SurveySectionMasterId               
        LEFT JOIN dbo.SurveyAnswerMaster SAM WITH(NOLOCK)              
            ON SAM.SurveyQuestionMasterID = SQM.SurveyQuestionMasterID                 
        INNER JOIN dbo.SurveyInputTypes SIT WITH(NOLOCK)               
            ON SIT.SurveyInputTypeID = SQM.SurveyInputTypeID              
        INNER JOIN SurveyMaster sm WITH(NOLOCK)               
            ON sm.SurveyMasterId = ssm.SurveyMasterID                
        INNER JOIN SurveyTypeMaster stm WITH(NOLOCK)              
            ON sm.SurveyTypeMasterId = stm.SurveyTypeMasterId               
        LEFT JOIN AnswerFilter AF              
            ON AF.SurveyQuestionMasterId = SQM.SurveyQuestionMasterID 
           -- AND AF.SurveyAnswerMasterId = SAM.SurveyAnswerMasterID      
        WHERE SQM.CompanyID = @CompanyID                        
            AND sm.SurveyMasterId = @SurveyMasterId  
        ORDER BY SQM.SurveyQuestionMasterID ASC               
                
        OPTION (RECOMPILE);        
    END TRY            
    BEGIN CATCH                
        EXEC uspErrorHandling;                
    END CATCH;               
END;

GO

