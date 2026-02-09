

CREATE FUNCTION [dbo].[udf_UnsubscribeFromSMS] (@CandidateID INT)
RETURNS BIT
AS
BEGIN
    DECLARE @Result BIT;

    -- Check if the candidate has the flag with FlagID = 2
    IF EXISTS (
        SELECT 1
        FROM Beta_vw_Candidate_Flags WITH (NOLOCK)
        WHERE CandidateID = @CandidateID
          AND UnSubscribedSMS = 1
    )
    BEGIN
        SET @Result = 1; -- Candidate is unsubscribed from SMS
    END
    ELSE
    BEGIN
        SET @Result = 0; -- Candidate is not unsubscribed from SMS
    END

    RETURN @Result;
END;

GO

