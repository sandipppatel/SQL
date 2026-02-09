CREATE PROCEDURE [Beta_usp_GetAll_Notification_RequirementUpdate]
-- ===============================================
-- Author		: Shailesh Desai
-- Create date	: 04-July-2024
-- Description	: Get all notification for Requirement Update
-- ================================================
@CompanyID TINYINT = 1,
@PageNo INT = 1,
@PageSize INT = 10,
@FromDate VARCHAr(255)=NULL,
@ToDate VARCHAr(255)=NULL
AS
BEGIN
	BEGIN TRY	
	
	DECLARE @FirstRec INT 
	SELECT @FirstRec = (@PageNo - 1) * @PageSize

	SELECT 
    ROW_NUMBER() OVER(ORDER BY RCL.RequirementChangedLogID DESC) AS SRNo,
    CASE WHEN RCL.FieldName = 'ClientID' THEN 'Client  '
		WHEN RCL.FieldName = 'SubClientID' THEN 'Sub-Client'
		WHEN RCL.FieldName = 'PayRateTypeID' THEN 'Rate Type'
		WHEN RCL.FieldName = 'StatusID' THEN 'Status'
		WHEN RCL.FieldName = 'RequirementDurationValue' THEN 'Duration'
		WHEN RCL.FieldName = 'IsRemoteLocation' THEN 'Remote Location'
		WHEN RCL.FieldName = 'BillRateFromClient' THEN 'Bill Rate from Client'
		WHEN RCL.FieldName = 'ActualBillRate' THEN 'Actual Bill Rate'
		WHEN RCL.FieldName = 'PayRateToCandidate' THEN 'Pay Rate to Candidate'
		WHEN RCL.FieldName = 'MinPayRate' THEN 'Minimum Pay rate'
		WHEN RCL.FieldName = 'MaxPayRate' THEN 'Maximum Pay rate'
		WHEN RCL.FieldName = 'Address1' THEN 'Address'
		WHEN RCL.FieldName = 'RequirementUpdateClientText' THEN 'Client Update'
		WHEN RCL.FieldName = 'SubjectLine' THEN 'Subject Line'
		WHEN RCL.FieldName = 'RequirementJobDescription' THEN 'Job Description'
		WHEN RCL.FieldName = 'IntakeCallOrSpotlightCallNotes' THEN 'Intake Call/ Spotlight call notes status'		
		WHEN RCL.FieldName = 'ZIPCode' THEN 'ZIP Code'
		WHEN RCL.FieldName = 'PayRateComments' THEN 'Pay Rate Comments'
		ELSE RCL.FieldName
		END AS FieldName,
    CASE WHEN RCL.FieldName = 'ClientID' 
            THEN COALESCE(
                (SELECT ClientName FROM ClientMaster WHERE ClientID = CAST(RCL.OldValue AS INT)), 
                CASE WHEN RCL.OldValue = 0 THEN '' ELSE RCL.OldValue END)
		WHEN RCL.FieldName = 'SubClientID'
			THEN COALESCE(
                (SELECT SubClientDescription FROM SubClient WHERE SubClientID = CAST(RCL.OldValue AS INT)), 
                CASE WHEN RCL.OldValue = 0 THEN '' ELSE RCL.OldValue END)
		WHEN RCL.FieldName = 'PayRateTypeID'
			THEN COALESCE(
                (SELECT PayRateTypeText FROM PayRateTypeMaster WHERE PayRateTypeID = CAST(RCL.OldValue AS INT)), 
                CASE WHEN RCL.OldValue = 0 THEN '' ELSE RCL.OldValue END)
		WHEN RCL.FieldName = 'StatusID'
			THEN COALESCE(
                (SELECT StatusName FROM StatusMaster WHERE StatusID = CAST(RCL.OldValue AS INT)), 
                CASE WHEN RCL.OldValue = 0 THEN '' ELSE RCL.OldValue END)
        ELSE RCL.OldValue
    END AS OldValue,
    CASE 
        WHEN RCL.FieldName = 'ClientID' 
            THEN COALESCE(
                (SELECT ClientName FROM ClientMaster WHERE ClientID = CAST(RCL.NewValue AS INT)), 
                CASE WHEN RCL.NewValue = 0 THEN '' ELSE RCL.NewValue END)
		WHEN RCL.FieldName = 'SubClientID'
			THEN COALESCE(
                (SELECT SubClientDescription FROM SubClient WHERE SubClientID = CAST(RCL.NewValue AS INT)), 
                CASE WHEN RCL.NewValue = 0 THEN '' ELSE RCL.NewValue END)
		WHEN RCL.FieldName = 'PayRateTypeID'
			THEN COALESCE(
                (SELECT PayRateTypeText FROM PayRateTypeMaster WHERE PayRateTypeID = CAST(RCL.NewValue AS INT)), 
                CASE WHEN RCL.NewValue = 0 THEN '' ELSE RCL.NewValue END)
		WHEN RCL.FieldName = 'StatusID'
			THEN COALESCE(
                (SELECT StatusName FROM StatusMaster WHERE StatusID = CAST(RCL.NewValue AS INT)), 
                CASE WHEN RCL.NewValue = 0 THEN '' ELSE RCL.NewValue END)
        ELSE RCL.NewValue
    END AS NewValue,
    RM.RequirementCode,
    UM.DisplayUserName,
    FORMAT(RCL.CreatedDate, 'MM/dd/yyyy HH:mm:ss') AS CreatedDate,
    RM.RequirementID,
    COUNT(1) OVER() AS TotalCount
	FROM RequirementChangedLog RCL WITH(NOLOCK)
	INNER JOIN RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = RCL.RequirementID
	INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = RCL.CreatedBy
	WHERE CAST(RCL.CreatedDate AS DATE) BETWEEN CAST(@FromDate AS DATE) AND CAST(@ToDate AS DATE)
	ORDER BY RCL.RequirementChangedLogID DESC

	OFFSET @FirstRec ROWS  FETCH  NEXT @PageSize Rows ONLY OPTION(RECOMPILE);
END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

