



CREATE PROCEDURE [Beta_usp_IU_Candidate_JobTypeTypes] 
-- =============================================
	-- Author :HARESH KYADA 
	-- Create date	: 09/13/2017
	--Description :	Insert/update Candidate JobType Details
-- =============================================
(
@CandidateID INT = 0
,@JobTypeIDs VARCHAR(MAX) = NULL
,@CompanyID TINYINT=NULL
)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
    
    DECLARE @tblJobTypesType TABLE(rowId INT,JobTypeID INT)

 IF(@JobTypeIDs is not null or @JobTypeIDs!='')
	BEGIN
		INSERT INTO @tblJobTypesType
			SELECT * FROM DelimitedSplit8K(@JobTypeIDs, ',')

		DELETE FROM CandidateJobtypeTxn WHERE CandidateID=@CandidateID
			AND JobTypeID NOT IN (SELECT JobTypeID FROM @tblJobTypesType)
		
		INSERT INTO CandidateJobtypeTxn(CandidateID,JobTypeID,CompanyID)
            SELECT @CandidateID,JobTypeID ,@CompanyID 
				FROM @tblJobTypesType 
			WHERE JobTypeID NOT IN
				(SELECT JobTypeID FROM CandidateJobtypeTxn WHERE CandidateID=@CandidateID)
	END

    SELECT 1 AS SUCCESS
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

