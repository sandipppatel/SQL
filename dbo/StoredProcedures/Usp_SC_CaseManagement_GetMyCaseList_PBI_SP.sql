

CREATE PROCEDURE [Usp_SC_CaseManagement_GetMyCaseList_PBI_SP] 
	/*--------------------------------------------------------------
	Author		: Haresh Kyada
	Created On	: 06 SEP 2023
	Description	: List of Case 
	Parameters	: exec [GetMyCaseList_PBI]  
	---------------------------------------------------------------------*/

	--EXEC [dbo].[GetMyCaseList_PBI]

	--(	
		--DECLARE @ClientID INT,
		--@ID int = NULL,
		--@CreatedByID int = NULL,
		--@AssignedToID int = NULL,
		--@EntityIDs varchar(max)=null, 
		--@RequestTypeIDs varchar(max)=null, 
		--@PriorityIDs varchar(max)=null, 
		--@StatusIDs varchar(max)=null, 
		--@OwnerIDs varchar(max)=null, 
		--@CandidateIDs varchar(max)=null, 
		--@DueDateFrom datetime = null,
		--@DueDateTo datetime = null,
		--@CreatedDateFrom datetime = null,
		--@CreatedDateTo datetime = null,
		--@CandidateName nvarchar(max)=null, 
		--@CreatedByName nvarchar(max)=null, 
		--@OwnerShipName nvarchar(max)=null, 
		--@AssignedToName nvarchar(max)=null, 
		----@PageStart INT = 0,
		----@PageSize INT = 10,
		--@SortColumn INT = 1,
		--@SortOrder NVARCHAR(10) = 'ASC'	
	--)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE @DATA TABLE (
						RequestID	int	NOT NULL,
						RequestTypeID	int	NOT NULL,
						EntityID	int	NOT NULL,
						PriorityID	int	NOT NULL,
						StatusID	int	NOT NULL,
						CreatedBy	int	NOT NULL,
						CreatedOn	datetime	NOT NULL,
						UpdatedBy	int	NULL,
						UpdatedOn	datetime	NULL,
						OwnerShipID	int	NULL,
						CC	nvarchar(100) NULL,
						DueDate	DATETIME	NULL,
						CandidateID	int	NULL,
						EntityName	NVARCHAR(100)	NULL,
						RequestTypeName	NVARCHAR(100)	NULL,
						PriorityName	NVARCHAR(100)	NULL,
						StatusName	NVARCHAR(100)	NULL,
						CreatedByName	VARCHAR(25)	NULL,
						UpdatedByName	VARCHAR(25) NULL,
						OwnerShipName	NVARCHAR(100)	NULL,
						CandidateName	VARCHAR(100)	NULL,
						AssignedToName	VARCHAR(MAX)	NULL,
						RequestFrom VARCHAR(100) NULL,
						Channel VARCHAR(100) NULL,
						StatusAvgTimeinHr INT NULL
				)

		INSERT INTO @DATA
			SELECT 
				R.RequestID, R.RequestTypeID, R.EntityID, R.PriorityID, R.StatusID, R.CreatedBy, R.CreatedOn, R.UpdatedBy, R.UpdatedOn, R.OwnerShipID, R.CC, R.DueDate, R.CandidateID,
				DBO.GetMasterValue(R.EntityID) as EntityName,
				[CaseManagementRequestType].[Name],
				DBO.GetMasterValue(R.PriorityID) PriorityName,
				DBO.GetMasterValue(R.StatusID) StatusName,
				CreatedByName,
				UpdateByName,
				OwnerShipName,
				CandidateName,
				AssignedToName,
				R.RequestFrom ,
				C.Name as Channel, 
				StatusAvgTimeinHr = CAST(DateDiff( Hour, cast(R.CreatedOn AS datetime), cast(R.UpdatedOn as datetime)) AS BIGINT)
			FROM [CaseManagementRequest] AS R WITH(NOLOCK)
			INNER JOIN [CaseManagementRequestType] WITH(NOLOCK) ON CaseManagementRequestType.RequestTypeID = R.RequestTypeID
			INNER JOIN CaseManagementClient c WITH(NOLOCK) ON C.ClientID  = [CaseManagementRequestType].ClientID
			Where C.ClientID = 4
	 --WHERE [CaseManagementRequestType].ClientID = @ClientID
			--	AND (@ID IS NULL OR @ID = 0 OR R.RequestID = @ID)
			--	AND (@CreatedByID IS NULL OR @CreatedByID = 0 OR R.CreatedBy = @CreatedByID)
			--	AND (@AssignedToID IS NULL OR @AssignedToID = 0 OR @AssignedToID  IN (SELECT ID FROM DBO.fnStringToIntArray(R.AssignedTo)))
			--	AND (@EntityIDs IS NULL OR @EntityIDs = '' OR R.EntityID IN (SELECT ID FROM DBO.fnStringToIntArray(@EntityIDs)))
			--	AND (@RequestTypeIDs IS NULL OR @RequestTypeIDs = '' OR R.RequestTypeID IN (SELECT ID FROM DBO.fnStringToIntArray(@RequestTypeIDs)))
			--	AND (@PriorityIDs IS NULL OR @PriorityIDs = '' OR R.PriorityID IN (SELECT ID FROM DBO.fnStringToIntArray(@PriorityIDs)))
			--	AND (@StatusIDs IS NULL OR @StatusIDs = '' OR R.StatusID IN (SELECT ID FROM DBO.fnStringToIntArray(@StatusIDs)))
			--	AND (@OwnerIDs IS NULL OR @OwnerIDs = '' OR R.OwnerShipID IN (SELECT ID FROM DBO.fnStringToIntArray(@OwnerIDs)))
			--	AND (@CandidateIDs IS NULL OR @CandidateIDs = '' OR @CandidateIDs = '0' OR R.CandidateID IN (SELECT ID FROM DBO.fnStringToIntArray(@CandidateIDs)))
			--	AND (@CandidateName IS NULL OR @CandidateName = '' OR R.CandidateName = @CandidateName)
			--	AND (@CreatedByName IS NULL OR @CreatedByName = '' OR R.CreatedByName = @CreatedByName)
			--	AND (@OwnerShipName IS NULL OR @OwnerShipName = '' OR R.OwnerShipName = @OwnerShipName)
			--	AND (@AssignedToName IS NULL OR @AssignedToName = '' OR R.AssignedToName LIKE '%' + @AssignedToName + '%')
			--	AND (@DueDateFrom IS NULL OR @DueDateFrom < R.DueDate)
			--	AND (@DueDateTo IS NULL OR R.DueDate < @DueDateTo )
			--	AND (@CreatedDateFrom IS NULL OR @CreatedDateFrom < R.CreatedOn)
			--	AND (@CreatedDateTo IS NULL OR R.CreatedOn < @CreatedDateTo )
			
		--SELECT * FROM 
		--(	
			SELECT
				--Count(*) over () AS TotalCount,
				RequestID,
				RequestTypeID,
				EntityID,
				PriorityID,
				StatusID,
				CreatedBy,
				--FORMAT(CreatedOn,'DD-MM-YYYY') AS CreatedOn,
				CreatedOn,
				UpdatedBy,
				UpdatedOn,
				OwnerShipID,
				CC,
				DueDate,
				REPLACE(CONVERT(VARCHAR(30), DueDate, 103),'/','-')AS DueDate,
				CandidateID,
				EntityName,
				RequestTypeName,
				PriorityName,
				StatusName,
				ISNULL(CreatedByName, '') AS CreatedByName,
				ISNULL(UpdatedByName, '') AS UpdatedByName,
				ISNULL(OwnerShipName, '') AS OwnerShipName,
				ISNULL(CandidateName, '') AS CandidateName,
				ISNULL(AssignedToName, '') AS AssignedToName,
				ISNULL(RequestFrom, '') AS RequestFrom,
				Channel,
				ISNULL(StatusAvgTimeinHr,0) StatusAvgTimeinHr
			FROM @DATA
		
		--) AS T 
		--ORDER BY RequestID
		--WHERE (((@PageSize = -1) And 1=1) OR (T.RowNum > @PageStart AND T.RowNum < (@PageStart + (@PageSize+1))))
	END

GO

