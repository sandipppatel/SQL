CREATE PROCEDURE [Beta_usp_Get_SMSCompose_Requirement]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 23-Feb-2024
-- Description	: Get SMS Text Actionwise.
-- Parameters	: Exec [Beta_usp_Get_SMSCompose_Requirement] 1,4445531,5,1081
-- =============================================
@CompanyID TINYINT
,@RequirementID INT=0
,@UserID INT=0	
,@CandidateIDs VARCHAR(500)= null
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

	IF (@CandidateIDs IS NOT NULL)
BEGIN
    DECLARE @FilteredCandidateIDs NVARCHAR(MAX);

    -- Filter out the unsubscribed candidates
    WITH FilteredCandidates AS (
        SELECT s.data AS CandidateID
        FROM dbo.Split(@CandidateIDs, ',') s
        WHERE NOT EXISTS (
            SELECT 1
            FROM Beta_vw_Candidate_Flags cm
            WHERE cm.CandidateID = s.data AND cm.UnSubscribedSMS = 1
        )
    )
    -- Rebind into a single comma-separated string
    SELECT @FilteredCandidateIDs = STUFF((
        SELECT ',' + CandidateID
        FROM FilteredCandidates
        FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '');

    -- Output the result (optional)
    set @CandidateIDs = @FilteredCandidateIDs;
END

		DECLARE @ActionDescription VARCHAR(500)
		
		SELECT RM.RequirementID,RM.RequirementCode,@CandidateIDs as CandidateIDs 
		FROM RequirementMaster RM WITH(NOLOCK) 
		WHERE RequirementID = @RequirementID;
     
	 SET NOCOUNT OFF;
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

