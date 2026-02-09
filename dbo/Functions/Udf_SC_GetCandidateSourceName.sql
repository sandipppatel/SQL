CREATE FUNCTION [dbo].[Udf_SC_GetCandidateSourceName]
(
-- =============================================
-- Author:		Vaibhavi Raval
-- Create date: 7 Sept 2021
-- Description:	Get Candidate Source name like 
--“Source: {ReferrerName} ({referrerType})”. 
--	Source: JPMorgan Chase (Client)
--	Source: Special Services (Support Provider)
--	Source: DisabilityIN NextGen
-- =============================================
	-- Add the parameters for the function here
	@CandidateID INT = 0
)
RETURNS VARCHAR(MAX)
AS
BEGIN
	-- Declare the return variable here
	DECLARE @ResultVar VARCHAR(500), @SourceText VARCHAR(100) = NULL, @SecondarySourceText VARCHAR(100) = NULL, @OtherCandidateSource VARCHAR(100) = NULL, 
	@CompanyName VARCHAR(100) = NULL

	
	SELECT @SourceText = (SELECT TOP 1 ISNULL(SourceText,'') FROM CandidateSourceMaster WITH(NOLOCK) WHERE CandidateSourceMasterID = CM.CandidateSourceMasterID),
	@SecondarySourceText = (SELECT TOP 1 ISNULL(SourceText,'') FROM CandidateSourceTxn WITH(NOLOCK) WHERE CandidateSourceTxnID = CM.CandidateSourceTxnID),
	 @OtherCandidateSource = ISNULL(CM.OtherCandidateSource,''),
	@CompanyName = 
	CASE 
							   WHEN CM.CompanyID = -1 AND CM.ClientID = -1 THEN CM.OtherCandidateSource
							  WHEN CM.CompanyID = -1 AND CM.ClientID = 0 THEN CM.OtherCandidateSource
							  WHEN CM.CandidateSourceTxnID = 7 THEN CM.OtherCandidateSource 							  
							  WHEN CM.CandidateSourceTxnID = 9 AND CM.AssignedJobCoach <> 0 THEN (Select DisplayUserName FROM UserMaster WITH(NOLOCK) WHERE UserID = CM.AssignedJobCoach)							  
							  WHEN CM.ClientID > 0 AND CM.CandidateSourceTxnID = 6 THEN client.ClientName
							  WHEN CM.CompanyID > 0 AND CM.CandidateSourceTxnID in(3,4) THEN Company.CompanyName
							  ELSE '' END
							  	
							  FROM CandidateMaster CM WITH(NOLOCK) 
							  LEFT JOIN CompanyMaster Company WITH (NOLOCK) ON Company.CompanyID = CM.CompanyID 
						   LEFT JOIN ClientMaster client WITH (NOLOCK) ON client.ClientID = CM.ClientID 
						   WHERE CM.CandidateID =@CandidateID

	SET @CompanyName = ISNULL(@CompanyName,'')

	DECLARE @FinalName VARCHAR(500) = NULL
	SELECT @FinalName  = (select 
	CASE WHEN @SecondarySourceText <> '' AND @CompanyName <> ''
	THEN @CompanyName + ' ('+@SecondarySourceText+')'
	WHEN @SecondarySourceText = '' AND @CompanyName <> ''
	THEN @CompanyName
	WHEN @SecondarySourceText <> '' AND @CompanyName = ''
	THEN @SecondarySourceText
	ELSE '' END)

	SET @FinalName = ISNULL(@FinalName,'')

	-- Add the T-SQL statements to compute the return value here	
	SET @ResultVar = 
	CASE WHEN @FinalName <> ''
	THEN @SourceText + ' - ' + @FinalName
	ELSE @SourceText END;

	-- Return the result of the function
	RETURN @ResultVar

END

GO

