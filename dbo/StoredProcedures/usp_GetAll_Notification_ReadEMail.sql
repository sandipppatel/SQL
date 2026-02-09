CREATE PROCEDURE [dbo].[usp_GetAll_Notification_ReadEMail]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 12-06-2018
-- Description	: Get all notification to userwise
-- =============================================
--DECLARE 	
	@PageNo INT = 1,
	@PageSize INT = 10,
	@UserID INT = 0,
	@flag INT = 0,
	@NotifyType VARCHAr(100)=NULL	
AS
BEGIN
	BEGIN TRY		

	DECLARE @FirstRec INT 
	SELECT @FirstRec = (@PageNo - 1) * @PageSize

	IF OBJECT_ID('tempdb..#TempNotifyType') IS NOT NULL
	BEGIN
		DROP TABLE #TempNotifyType 
	END
	Create TABLE #TempNotifyType (ID int)
	IF @NotifyType is null or @NotifyType=''
		BEGIN
			INSERT INTO #TempNotifyType
			select NotificationID FROM NotificationNameMaster WITH(NOLOCK)
		END
	ELSE
		BEGIN
			INSERT INTO #TempNotifyType
			SELECT Data FROM dbo.Split(@NotifyType,',')
		END


	Select MsgBody = REPLACE(
				REPLACE(
				    REPLACE(
					   REPLACE(
						  REPLACE(
							 REPLACE(NS.MessageBody,'#CandidateName#',  '<a style="color:#0090ff ! important;" target="_blank" href=http://staging.sourcepros.com/CandidateMaster/CandidateView/' + Convert(varchar(50), ISNULL(CN.CandidateID,'')) + '>' +  ISNULL(CN.CandidateName,'') + '</a>')
								,'#ReqCode#', '<a style="color:#0090ff ! important;" target="_blank" href=http://staging.sourcepros.com/Requirement/Details/' + Convert(varchar(50),ISNULL(CN.RequirementID,'')) + '>' +ISNULL(CN.RequirementCode,'')+ '</a>')
							 ,'#CandidateFirstName#',Left( ISNULL(CN.CandidateName,''), charindex(' ',  ISNULL(CN.CandidateName,'')) )) 
						  ,'#ReqID#',  ISNULL(CN.RequirementId,''))
					    ,'#CandidateID#', ISNULL(CN.CandidateID,''))
				    ,'#Username#', ISNULL(UM.DisplayUserName,''))
				    + CASE WHEN CN.NotificationOpenUrl IS NOT NULL then '. Please <a style="color:#0090ff ! important;" target="_blank" href="'+ CN.NotificationOpenUrl +'">Click here</a> to review' else '' END
					+ ' - <small>' +  isnull(FORMAT(cn.NotificationRequestDateTime , 'MM/dd/yyyy HH:mm:ss'),'') +'</small>'
			,NNM.NotificationName
			,CN.CloudNotificationID
			,cn.IsRead
			, COUNT(1) OVER() AS TotalCount
	FROM CloudNotification CN WITH(NOLOCK)
				--INNER JOIN UserTokenTxn UT WITH (NOLOCK) ON UT.UserID = CN.UserID   
                INNER JOIN UserMaster UM WITH (NOLOCK) ON CN.UserID = UM.UserID 
				INNER JOIN NotificationNameMaster NNM WITH (NOLOCK) ON NNM.NotificationID = CN.NotificationID
				INNER JOIN NotificationSetting NS WITH (NOLOCK) ON NS.NotificationSettingID = NNM.NotificationSettingID
				inner join #TempNotifyType nt on nt.ID=cn.NotificationID
             WHERE UM.IsActive = 1
               -- AND NotificationRequestDateTime <= getdate() 
				AND CAST(NotificationRequestDateTime as DATETIME) > DATEADD(HH,18,  CAST(CAST(DATEADD(dd,-1, getdate()) as date)as DATETIME))
			    AND CN.UserID = @UserID
				AND ((@flag = 1 and IsRead = 0)
				OR (@flag = 2 and 1 = 1))

	ORDER BY CN.CloudNotificationID DESC
	OFFSET @FirstRec ROWS  FETCH  NEXT @PageSize Rows ONLY OPTION(RECOMPILE);

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

