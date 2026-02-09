CREATE FUNCTION [dbo].[UDF_GetIfCandidateisCategorized]
-- =============================================
-- Author:		Vaibhavi Raval
-- Create date:	1 Oct 2020
-- Description:	Check if candidate is categorized or not
-- =============================================


(
-- Add the parameters for the function here
@CandidateID INT = 0
)
RETURNS BIT
AS
     BEGIN
         -- Declare the return variable here
         DECLARE @Flag BIT= 0;
         -- Add the T-SQL statements to compute the return value here
         IF EXISTS
         (
             SELECT 1
             FROM CandidateTypeTxn WITH(NOLOCK)
             WHERE CandidateId = @CandidateID
         )
             BEGIN
                 SET @Flag = 1;
             END;
         ELSE
             BEGIN
                 SET @Flag = 0;
             END;
         -- Return the result of the function
         RETURN @Flag;
     END;

GO

