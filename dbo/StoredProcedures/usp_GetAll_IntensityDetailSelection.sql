CREATE PROCEDURE [usp_GetAll_IntensityDetailSelection]
-- =============================================
-- Author		: Nehal
-- Create date	: 12-01-2016
-- Description	: Get All Record of dbo.IntensityDetailSelection
--Parameters	: Exec [usp_GetAll_IntensityDetailSelection] 1,0,1217759,'IntensityDetailID','1'
					
-- =============================================
  @PageNo INT = 1
 ,@PageSize INT = 0 
 ,@SelectionID INT = 0
 ,@OrderBy VARCHAR(100) = N'IntensityDetailID'
 ,@SortBy BIT = 0 -- ASC = 1, DESC = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		if(@PageSize=0)
			BEGIN
				SELECT @PageSize=Count(0) 
				FROM [dbo].IntensityDetailSelection WITH (NOLOCK)
			END
		

		DECLARE @firstRecord INT
		SET @firstRecord = (@PageNo - 1) * @PageSize 
		--added by Haresh For review status update in SP v2.0
		--Accept = 1
        --HoldOff = 2,//old sp=2
		--Reject = 3, //old sp =0
		--PendingAction = 4,
		--UnderReview = 5,
		--ReadyforSubmission=6, //
		--Submitted =7

		SELECT IDS.IntensityDetailID,
				IDS.SelectionID,
				IDS.IntensityMasterID,
				IDS.UserID,
				ResumeStatus=CASE WHEN IDS.ResumeStatus=3 then 0 
					WHEN IDS.ResumeStatus in(4,5,6,7) THEN 1
					ELSE 
						ids.ResumeStatus 
					END,
					
				IDS.IntensityComment,
				IDS.CommentDate,
				IDS.CommentBy,
				IM.IntensityDescription,
				UMForCmt.DisplayUserName
		FROM [dbo].IntensityDetailSelection IDS WITH (NOLOCK)
			LEFT OUTER JOIN IntensityMaster IM WITH (NOLOCK) ON IM.IntensityMasterID = IDS.IntensityMasterID
			LEFT OUTER JOIN IntensityType IT WITH (NOLOCK) ON IT.IntensityTypeID = IM.IntensityTypeID
			LEFT OUTER JOIN UserMaster UM WITH (NOLOCK) ON IDS.UserID = UM.UserID
			LEFT OUTER JOIN UserMaster UMForCmt WITH (NOLOCK) ON IDS.CommentBy = UMForCmt.UserID			
		WHERE IDS.SelectionID = @SelectionID
		ORDER BY 
					CASE WHEN @OrderBy = 'IntensityDetailID' and @SortBy=1 
						THEN IDS.IntensityDetailID
						END ASC,
					CASE WHEN @OrderBy = 'IntensityDetailID' and @SortBy=0 
						THEN IDS.IntensityDetailID
						END DESC		
			Offset @firstRecord ROWS
			FETCH NEXT @pageSize ROWS only 
				OPTION (RECOMPILE);

		SET NOCOUNT OFF;
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

