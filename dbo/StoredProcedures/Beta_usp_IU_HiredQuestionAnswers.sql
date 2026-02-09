CREATE PROCEDURE [dbo].[Beta_usp_IU_HiredQuestionAnswers]      
--Author  : Srishti Gaur          
--Created On : 25/06/2025          
--Description : get the questions      
    @AnswerData     dbo.HiredQuestionAnswerType READONLY,      
    @SelectionID    INT,        
    @CreatedBy      INT,      
    @CompanyID      TINYINT      
AS      
BEGIN      
    SET NOCOUNT ON;    
    
    BEGIN TRY    
        -- Step 1: Update only if the new answer is different    
        UPDATE FQA    
        SET     
            FQA.AnswerText = A.Answer,    
            FQA.ModifiedBy = @CreatedBy,    
            FQA.ModifiedDate = GETDATE()    
        FROM HiredQuestionAnswer FQA    
        INNER JOIN @AnswerData A     
            ON FQA.QuestionID = A.HiredQuestionsMetaDataID    
           AND FQA.SelectionID = @SelectionID    
           AND FQA.CompanyID = @CompanyID    
        WHERE     
            ISNULL(FQA.AnswerText, '') <> ISNULL(A.Answer, '');    
    
        -- Step 2: Insert new answers if they don't exist for this SelectionID and Company    
        INSERT INTO HiredQuestionAnswer (    
            SelectionID,    
            QuestionID,    
            AnswerText,    
            CreatedBy,    
            CreatedDate,    
            CompanyID    
        )    
        SELECT    
            @SelectionID,    
            A.HiredQuestionsMetaDataID,    
            A.Answer,    
            @CreatedBy,    
            GETDATE(),    
            @CompanyID    
        FROM @AnswerData A    
        WHERE NOT EXISTS (    
            SELECT 1     
            FROM HiredQuestionAnswer FQA    
            WHERE     
                FQA.QuestionID = A.HiredQuestionsMetaDataID    
                AND FQA.SelectionID = @SelectionID    
                AND FQA.CompanyID = @CompanyID    
        );    
    
        SELECT 1 AS Result;    
    
    END TRY    
    BEGIN CATCH    
        EXEC uspErrorHandling;    
    END CATCH    
END;

GO

