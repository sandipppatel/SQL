

CREATE PROCEDURE [Usp_Report_Requirement_SocialShare] 
/*
Author		: Haresh
Created On	: 29-MAR-2017
Description	: requirement social share candidate report details...............
Parameters	: 
		EXEC  [dbo].[Usp_Report_Requirement_SocialShare]
				@PageNo = 1,
				@PageSize = 500,
				@StartDate = N'2015-07-01',
				@EndDate = N'2015-08-26',
				@IsRegister = 1
*/
	@PageNo INT = 1
	,@PageSize INT = 10
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@IsRegister Bit= 1
	,@ShareWith varchar(20)=NULL 

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		IF @PageSize IS NULL
		BEGIN
			SET @PageSize = 10
		END
		DECLARE @firstRecord INT
		SET @firstRecord = (@pageNo - 1) * @pageSize 

		
		IF @StartDate IS NULL
		BEGIN
			SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))
		END

		IF @EndDate IS NULL
		BEGIN
			SET @EndDate = GETDATE()
		END;
	
		DECLARE @register BIT=NULL
		DECLARE @Notregister BIT=NULL
		
		IF @ShareWith=''
			SET @ShareWith=NULL


		IF @IsRegister=1
			SET @register=1
		ELSE
			SET @Notregister=0

	Select T.RequirementID
		,t.RequirementCode
		,t.CandidateID
		,t.CandidateName
		,t.Email
		,t.ShareWith
		,t.TypeOfCampaign
		,t.ShareDate
		,t.IsRegister
		,TotalCount=COUNT(0) OVER()
	FROM 
	(	SELECT RM.RequirementID
			,RequirementCode
			,cm.CandidateID
			,CandidateName=isNULL(CM.FirstName,'') +' ' + ISNULL(CM.LastName,'') 
			,CM.Email
			,ShareWith= CASE 
						 WHEN Rss.ShareWith='LI' THEN 'Linked-In' 
						 WHEN Rss.ShareWith='GP' THEN 'Google+'
						 WHEN Rss.ShareWith='FB' THEN 'Facebook'
						 WHEN Rss.ShareWith='TW' THEN 'Twitter'
						 ELSE '--'
					  END
			,TypeOfCampaign= CASE 
						 WHEN Rss.TypeOfCampaign='OP' THEN 'Organic Post' 
						 WHEN Rss.TypeOfCampaign='PPC' THEN 'Pay Per Click'
						 WHEN Rss.TypeOfCampaign='JP' THEN 'Job Posting'
						 WHEN Rss.TypeOfCampaign='FJP' THEN 'Free Job Posting'
						 WHEN Rss.TypeOfCampaign='PJP' THEN 'Paid Job Posting'
						 ELSE '--'
					  END		
			,RSS.ShareDate
			,Rss.IsRegister
		FROM RequirementMaster RM WITH(NOLOCK)
			INNER JOIN RequirementSocialShare RSS WITH(NOLOCK)
				ON RSS.RequirementID=RM.RequirementID
			INNER JOIN CandidateMaster CM WITH(NOLOCK)
				ON CM.CandidateID=RSS.CandidateID
		WHERE  RSS.IsRegister=@register 
			AND  RSS.ShareWith=isnull(@ShareWith,rss.sharewith)
			AND CAST( ShareDate AS DATE) 
				BETWEEN  CAST(ISNULL(@StartDate, ShareDate) AS DATE)
					AND CAST(ISNULL(@EndDate, ShareDate) AS DATE)
		UNION ALL
		SELECT RM.RequirementID
			,RequirementCode
			,CandidateID=cm.RCICandidateID
			,CandidateName=cm.Email
			,CM.Email
			,ShareWith= CASE 
						 WHEN Rss.ShareWith='LI' THEN 'Linked-In' 
						 WHEN Rss.ShareWith='GP' THEN 'Google+'
						 WHEN Rss.ShareWith='FB' THEN 'Facebook'
						 WHEN Rss.ShareWith='TW' THEN 'Twitter'
						 ELSE '--'
					  END
			,TypeOfCampaign= CASE 
						 WHEN Rss.TypeOfCampaign='OP' THEN 'Organic Post' 
						 WHEN Rss.TypeOfCampaign='PPC' THEN 'Pay Per Click'
						 WHEN Rss.TypeOfCampaign='JP' THEN 'Job Posting'
						 WHEN Rss.TypeOfCampaign='FJP' THEN 'Free Job Posting'
						 WHEN Rss.TypeOfCampaign='PJP' THEN 'Paid Job Posting'
						 ELSE '--'
					  END
			,RSS.ShareDate
			,Rss.IsRegister
		FROM RequirementMaster RM WITH(NOLOCK)
			INNER JOIN RequirementSocialShare RSS WITH(NOLOCK)
				ON RSS.RequirementID=RM.RequirementID
			INNER JOIN RCICandidate CM WITH(NOLOCK)
				ON CM.RCICandidateID=RSS.CandidateID				
		WHERE  RSS.IsRegister=@Notregister
			AND  RSS.ShareWith=isnull(@ShareWith,rss.sharewith)
			AND CAST( ShareDate AS DATE) 
				BETWEEN  CAST(ISNULL(@StartDate, ShareDate) AS DATE)
					AND CAST(ISNULL(@EndDate, ShareDate) AS DATE)

		) T
		ORDER BY T.ShareDate DESC --RequirementID ASC
		OFFSET @FIRSTRECORD ROWS
		FETCH NEXT @PAGESIZE ROWS ONLY OPTION (RECOMPILE);
					
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

