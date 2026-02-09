

CREATE PROCEDURE [Usp_IU_Job_CloudNotificationForCandApply]
--=============================================
--	Author		: Sandip Patel
--	Created On	: 23/11/2017
--	Description	: It fetch candidate list whom apply on job from career site. It is used for SQL Job schedule, this job should run every minute. 
/*	Select * from CloudNotification  Where NotificationID in (1)
	Parameters	: EXEC  [dbo].[Usp_IU_Job_CloudNotificationForCandApply]

*/
--=============================================
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		 
			 
		  DECLARE @Time DATETIME = Getdate()

 
				    INSERT INTO [dbo].CloudNotification
						  (
						   IsSend,
						   UserID,
						   CandidateID,
						   CandidateName,
						   RequirementID,
						   RequirementCode,
						   NotificationRequestDateTime,
						   NotificationID
						  )
						 ----------------  Only For TL
						   SELECT DISTINCT 0 AS IsSend,
							    xx.UserId AS UserId,
							    CM.CandidateID,
							    isnull(CM.FirstName, '')+' '+isnull(CM.LastName, '') AS CandidateName,
							    RM.RequirementID,
							    RM.RequirementCode,
							    @Time,
							    1
						  FROM [dbo].Selection S WITH (NOLOCK)
							  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
							  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
							  INNER JOIN CandidatePortal CP WITH (NOLOCK) ON CP.CandidateID = CM.CandidateID
							  INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
							  LEFT JOIN RequirementAssignTxn RAT WITH (NOLOCK) ON RAT.RequirementID = RM.RequirementID and IsRequirementAssignedActive = 1
							  CROSS APPLY
								    (
									   SELECT UT.TokenID,
											UT.UserId
									   FROM UserTokenTxn UT WITH (NOLOCK)
										   INNER JOIN UserMaster UM WITH (NOLOCK) ON UT.UserID = UM.UserID
																			AND um.IsActive = 1
																			AND (RUT.TeamLead = UM.UserID
																				    OR 
																				    RAT.UserID = UM.UserID)
								    ) xx
						  WHERE CP.PortalNameID IN(19)
							  AND CONVERT(DATE, CM.CreatedDate) = CONVERT(DATE, @Time)
							  AND NOT EXISTS
								(
								    SELECT 1
								    FROM CloudNotification CN
								    WHERE S.CandidateID = CN.CandidateID and S.RequirementID = cn.RequirementID AND CN.UserID = xx.UserId
								)
						  
						 
						 
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
	 
		EXEC uspErrorHandling
	END CATCH;
END

GO

