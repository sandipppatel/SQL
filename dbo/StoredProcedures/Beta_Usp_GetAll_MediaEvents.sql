
CREATE PROCEDURE [Beta_Usp_GetAll_MediaEvents]
-- =============================================
-- Author		: Apeksha Patel
-- Create date	: 11-Oct-2019
-- Description	: Get All Events
--Parameters	: Exec [Beta_Usp_GetAll_MediaEvents] 
-- =============================================

AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY

			--- For List Of Upcoming Events ---
			SELECT  
			MM.MediaMasterID
			,MM.MediaStatusID
			,MM.MediaTypeMasterID
			,MM.Description
			,MM.MediaURL
			,MM.Title
			,(SELECT FORMAT (MM.PostedDate, 'MMMM dd, yyyy')) as PostedDate
			,MFM.FileContent
			,MFM.FileExtension
			,MFM.FileName
			,MFM.FileType
			,MFM.YouTubeURL AS MediaYouTubeURL
			,MM.SortID
			,COUNT(1) OVER() AS TotalCount
			,EDT.EventDetailTxnID
			,EDT.StartDate AS EventStartDate
			,EDT.EndDate AS EventEndDate
			,EDT.BoothNo
			,EDT.Address AS EventAddress
			,EDT.OurRoleInEvent
			 ,CASE 
				when (EDT.StartDate = EDT.EndDate)
				then FORMAT (EDT.StartDate, 'MMM dd, yyyy')				
				 
				WHEN (EDT.EndDate > EDT.StartDate and (DATEPART(year, EDT.EndDate) = DATEPART(year, EDT.StartDate)) and (DATEPART(MONTH, EDT.EndDate) = DATEPART(MONTH, EDT.StartDate)))
				THEN FORMAT(EDT.StartDate, 'MMM') + ' ' + DATENAME(day,EDT.StartDate)  + '-' + DATENAME(day,EDT.EndDate) +', ' + DATENAME(year,EDT.StartDate)				
				 
				WHEN ((DATEPART(year, EDT.EndDate) = DATEPART(year, EDT.StartDate)) and (DATEPART(MONTH, EDT.EndDate) != DATEPART(MONTH, EDT.StartDate)))
				THEN FORMAT(EDT.StartDate, 'MMM') + ' ' + DATENAME(day,EDT.StartDate)  +' - ' + ' '+FORMAT(EDT.EndDate, 'MMM')+ ' '+ DATENAME(day,EDT.EndDate)   +', ' + DATENAME(year,EDT.StartDate)
				
				
				WHEN (DATEPART(year, EDT.EndDate) != DATEPART(year, EDT.StartDate))
				THEN FORMAT(EDT.StartDate, 'MMM') + ' ' + DATENAME(day,EDT.StartDate)  + ', ' + DATENAME(year,EDT.StartDate) + ' -' + DATENAME(day,EDT.EndDate)+ ' ' + FORMAT(EDT.EndDate, 'MMM')  +', ' + DATENAME(year,EDT.EndDate)
				END AS EventDisplayDate
			,EDT.GalleryURL
			,(SELECT COUNT(EventGalleryFileTxnID) FROM EventGalleryFileTxn EGF WITH(NOLOCK)
				WHERE EGF.MediaMasterID = MM.MediaMasterID AND EGF.IsActive = 1
			) GalleryExists
			FROM MediaMaster MM WITH(NOLOCK)
			INNER JOIN MediaTypeMaster MTM WITH(NOLOCK) ON MTM.MediaTypeMasterID = MM.MediaTypeMasterID
			INNER JOIN MediaStatusMaster MSM WITH(NOLOCK) ON MSM.MediaStatusID = MM.MediaStatusID
			LEFT JOIN MediaFileTxn MFM WITH(NOLOCK) ON MFM.MediaMasterID = MM.MediaMasterID
			LEFT JOIN EventDetailTxn EDT WITH(NOLOCK) ON EDT.MediaMasterID = MM.MediaMasterID
			WHERE MSM.MediaStatusID = 2 -- Published
			AND MTM.MediaTypeMasterID = 4 -- Events
			AND (
			(EDT.EndDate IS NOT NULL AND EDT.EndDate <> ''  AND CAST(EDT.EndDate AS date) >= CAST(GETDATE() AS date))
			--OR
			--(EDT.StartDate IS NOT NULL AND EDT.StartDate <> ''  AND EDT.StartDate >= GETDATE())
			)
			ORDER BY EDT.StartDate DESC


			--- For List Of Recent Events ---
			SELECT  
			MM.MediaMasterID
			,MM.MediaStatusID
			,MM.MediaTypeMasterID
			,MM.Description
			,MM.MediaURL
			,MM.Title
			,(SELECT FORMAT (MM.PostedDate, 'MMMM dd, yyyy')) as PostedDate
			,MFM.FileContent
			,MFM.FileExtension
			,MFM.FileName
			,MFM.FileType
			,MFM.YouTubeURL AS MediaYouTubeURL
			,MM.SortID
			,COUNT(1) OVER() AS TotalCount
			,EDT.EventDetailTxnID
			,EDT.StartDate AS EventStartDate
			,EDT.EndDate AS EventEndDate
			,EDT.BoothNo
			,EDT.Address AS EventAddress
			,EDT.OurRoleInEvent
			,CASE 
				when (EDT.StartDate = EDT.EndDate)
				then FORMAT (EDT.StartDate, 'MMM dd, yyyy')				
				 
				WHEN (EDT.EndDate > EDT.StartDate and (DATEPART(year, EDT.EndDate) = DATEPART(year, EDT.StartDate)) and (DATEPART(MONTH, EDT.EndDate) = DATEPART(MONTH, EDT.StartDate)))
				THEN FORMAT(EDT.StartDate, 'MMM') + ' ' + DATENAME(day,EDT.StartDate)  + '-' + DATENAME(day,EDT.EndDate) +', ' + DATENAME(year,EDT.StartDate)				
				 
				WHEN ((DATEPART(year, EDT.EndDate) = DATEPART(year, EDT.StartDate)) and (DATEPART(MONTH, EDT.EndDate) != DATEPART(MONTH, EDT.StartDate)))
				THEN FORMAT(EDT.StartDate, 'MMM') + ' ' + DATENAME(day,EDT.StartDate)  +' - ' + ' '+FORMAT(EDT.EndDate, 'MMM')+ ' '+ DATENAME(day,EDT.EndDate)   +', ' + DATENAME(year,EDT.StartDate)
				
				
				WHEN (DATEPART(year, EDT.EndDate) != DATEPART(year, EDT.StartDate))
				THEN FORMAT(EDT.StartDate, 'MMM') + ' ' + DATENAME(day,EDT.StartDate)  + ', ' + DATENAME(year,EDT.StartDate) + ' -' + DATENAME(day,EDT.EndDate)+ ' ' + FORMAT(EDT.EndDate, 'MMM')  +', ' + DATENAME(year,EDT.EndDate)
				END AS EventDisplayDate
			,EDT.GalleryURL
			,(SELECT COUNT(EventGalleryFileTxnID) FROM EventGalleryFileTxn EGF WITH(NOLOCK)
				WHERE EGF.MediaMasterID = MM.MediaMasterID AND EGF.IsActive = 1
			) GalleryExists
			FROM MediaMaster MM WITH(NOLOCK)
			INNER JOIN MediaTypeMaster MTM WITH(NOLOCK) ON MTM.MediaTypeMasterID = MM.MediaTypeMasterID
			INNER JOIN MediaStatusMaster MSM WITH(NOLOCK) ON MSM.MediaStatusID = MM.MediaStatusID
			LEFT JOIN MediaFileTxn MFM WITH(NOLOCK) ON MFM.MediaMasterID = MM.MediaMasterID
			LEFT JOIN EventDetailTxn EDT WITH(NOLOCK) ON EDT.MediaMasterID = MM.MediaMasterID
			WHERE MSM.MediaStatusID = 2 -- Published
			AND MTM.MediaTypeMasterID = 4 -- Events
			AND (
			(EDT.EndDate IS NOT NULL AND EDT.EndDate <> ''  AND CAST(EDT.EndDate AS date) < CAST(GETDATE() AS date))
			--OR
			--(EDT.StartDate IS NOT NULL AND EDT.StartDate <> ''  AND EDT.StartDate < GETDATE())
			)
			ORDER BY EDT.StartDate DESC
			
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

