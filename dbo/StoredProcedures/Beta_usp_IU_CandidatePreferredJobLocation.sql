CREATE PROCEDURE [Beta_usp_IU_CandidatePreferredJobLocation]
-- =============================================
    -- Author : Shailesh Desai
    -- Create date    : 14/Nov/2022
    -- Description    : Insert/update CandidateJobLocation
    -- Parameters    : Exec [Beta_usp_IU_CandidateJobLocation] 1,360596
-- =============================================
-- Add the parameters for the stored procedure here        
@CandidateJobLocationID int=0
,@CandidateID int =0    
AS
BEGIN
    BEGIN TRY
    -- SET NOCOUNT ON added to prevent extra result sets from
    
    SET NOCOUNT ON;



   IF(@CandidateJobLocationID <> 0)        
        BEGIN
            IF(NOT EXISTS(SELECT 1 FROM [CandidatePreferedLocationTxn] WITH(NOLOCK) WHERE CandidateID = @CandidateID))
                BEGIN
                    INSERT INTO [dbo].[CandidatePreferedLocationTxn]
                        (
                            CandidateJobLocationID
                            ,CandidateID
                        )  
                    VALUES
                        (@CandidateJobLocationID
                        ,@CandidateID                        
                        )
                END
            ELSE
                BEGIN
                    UPDATE  [dbo].[CandidatePreferedLocationTxn]
                            SET CandidateJobLocationID=@CandidateJobLocationID
                        WHERE CandidateID=@CandidateID     
                END
        END
    --update
    ELSE
        BEGIN
            DELETE [dbo].[CandidatePreferedLocationTxn]
                WHERE CandidateID=@CandidateID
        END        
    END TRY       
    BEGIN CATCH
        EXEC dbo.uspErrorHandling
    END CATCH;
END

GO

