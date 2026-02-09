CREATE PROCEDURE [Beta_usp_GetAll_Matching_RequirementQuestion]
-- =============================================
--	Author : Haresh Kyada
--	Create date : 11-12-2019
--	Description : Get assessment question on requirement level to based on jobtitle match on requirement
--	EXEC Beta_usp_GetAll_Matching_RequirementQuestion 1,20,42449,1
-- =============================================	
@PageNo INT = 1
,@PageSize INT = 10
,@RequirementID INT=NULL
,@CompanyID TINYINT = NULL	
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;
		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)				  				
				FROM RequirementMaster RM WITH(NOLOCK)
				INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID=RM.JobTitleID
				INNER JOIN RequirementMaster RMQ WITH(NOLOCK) ON RMq.JobTitleID=RM.JobTitleID
				INNER JOIN RequirementQuestion RQ WITH(NOLOCK) ON RQ.RequirementID=RMQ.RequirementID
				where RM.RequirementID=@RequirementID
		AND RM.CompanyID=@CompanyID
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT rm.RequirementID
			,rm.RequirementCode
			,rm.PositionsOpened
			,rm.Slots
			,jtm.JobTitleText
			,cm.ClientName
			,am.ZIPCode
			,AM.MainAddress
			,AM.FullAddress
			,rutxn.IsTLApproved
			,rutxn.IsRCApproved
		FROM RequirementMaster rm WITH (NOLOCK)
		INNER JOIN JobTitleMaster jtm WITH (NOLOCK) ON jtm.JobTitleID = rm.JobTitleID
		INNER JOIN ClientMaster cm WITH (NOLOCK) ON cm.ClientID = rm.ClientID
		LEFT OUTER JOIN RequirementLocation rl WITH (NOLOCK) ON rl.RequirementID = rm.RequirementID
		LEFT OUTER JOIN Beta_vw_AddressDetail am WITH (NOLOCK) ON rl.AddressID = am.AddressID
		LEFT OUTER JOIN RequirementUserTxn rutxn WITH (NOLOCK) ON rutxn.RequirementID = rm.RequirementID
		WHERE RM.CompanyID=@CompanyID 
			AND rm.RequirementID = @RequirementID

		SELECT Rmq.RequirementID
			,RMq.RequirementCode
			,JTM.JobTitleText
			,RS.MandatorySkill1
			,Rs.MandatorySkill2
			,Rs.MandatorySkill3
			,RS.MandatorySkill4 
		FROM RequirementMaster RM WITH(NOLOCK)
		INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID=RM.JobTitleID
		INNER JOIN RequirementMaster RMQ WITH(NOLOCK) ON RMq.JobTitleID=RM.JobTitleID
		LEFT JOIN RequirementSkill RS WITH(NOLOCK) ON Rs.RequirementID=RMQ.RequirementID
		INNER JOIN RequirementQuestion RQ WITH(NOLOCK) ON RQ.RequirementID=RMQ.RequirementID 
		WHERE RM.RequirementID=@RequirementID
			AND RM.CompanyID=@CompanyID
			AND NOT Exists(select 1 from RequirementQuestion RD WHERE RD.RequirementID=RM.RequirementID)
		ORDER BY RMQ.RequirementID DESC 
		Offset @firstRecord rows
		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

