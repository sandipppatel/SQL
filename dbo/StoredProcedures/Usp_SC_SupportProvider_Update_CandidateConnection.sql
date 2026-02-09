
CREATE PROCEDURE[Usp_SC_SupportProvider_Update_CandidateConnection]

-- =============================================
-- Author		: Haresh
-- Create date	: 03-AUG-2023
-- Description	: update support provider connection request
-- =============================================
AS
BEGIN
	BEGIN TRY
	 SET NOCOUNT ON;             
	SELECT candidateID,ROW_NUMBER()OVER (ORDER BY candidateID ASC)rownum,CM.companyID
	INTO #TMP
	FROM candidateMAster CM WITH(NOLOCK)
	INNER JOIN CompanyMaster com WITH(NOLOCK)
		ON com.companyID=CM.companyID
	WHERE CM.companyID not in(0,-1,1,32)
	AND CM.companyID IS NOT NULL AND CandidateID NOT IN (SELECT CandidateID FROM CandidateCompanyMaster WITH(NOLOCK))

	DECLARE @min int=1
	DECLARE @max INT=0
	SELECT @Max=MAX(rownum) FROM #TMP
	
	WHILE @min<=@Max
		BEGIN
			DECLARE @ID INT=0
			DECLARE @companyID INT=0
			insert into CandidateCompanyMaster(CandidateID,CompanyID,IsActive,StatusID,IsProviderEditMyProfile,CreatedDate,ModifiedDate)
			SELECT CandidateID,companyID,1,2,1,GETDATE(),GETDATE()
			FROM #TMP WHERE Rownum=@min
		
			SELECT @companyID=companyID FROM #TMP WHERE Rownum=@min
		
			declare @userID INT=0
			select TOP 1 @userID=userID FROM USerMAster WHERE companyID=@companyID AND IsActive=1
			IF(@userID=0)
				BEGIN
					SET @userID=NULL
				END

			SET @ID=IDENT_CURRENT('CandidateCompanyMaster')
			IF(@ID>0  )
				BEGIN
					insert CandidateCompanyTxn(CandidateCompanyID,StatusID,ApproveDeclineBy,ApproveDeclineDate,Description)
					SELECT @ID,2,@userID,GETDATE(),NULL
				END
			SET @Min=@Min+1
		END

		DROP TABLE #TMP


	 SET NOCOUNT OFF;
	 END TRY
	 BEGIN CATCH
		EXEC dbo.uspErrorHandling;
	 END CATCH;
END;

GO

