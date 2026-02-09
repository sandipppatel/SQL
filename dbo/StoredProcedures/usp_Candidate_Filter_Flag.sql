

---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [usp_Candidate_Filter_Flag]
/*
Author		:	Haresh 
Created date:	20-03-2018
Description	:	Get Filter Flag ID based on Role
Parameters	:	EXEC [dbo].[usp_Candidate_Filter_Flag]
*/
(
@RoleID INT = NULL
)
AS
BEGIN
	BEGIN TRY
		IF @RoleID in(1, 2, 5, 6, 9, 14 )
			BEGIN
				select 10 [Status], 'All' as [Message],1 id
                union select 4, 'Archived',2
                union select 8, 'Not Hirable',3
                union select 11,'Unsubscribe',4
                union select 9, 'Rangam - H1',5
                union select 5, 'Hotlist',6
                union select 12,'Rangam Career Site',7
                union select 15,'TSC Candidate',8
                union select 16,'SourceVets (ViaQuest)',9
                union select 17,'RCI Veteran',10
                union select 18,'Pipeline',11
			 union select 19,'Veteran/Millatry',12
			 union select 21,'Student',21
			order by id asc
			END
		ELSE
			BEGIN
			select 10 [Status], 'All' as [Message],1 id
                union select 4, 'Archived',2
                union select 9, 'Rangam - H1',3
                union select 5, 'Hotlist',4
                union select 12,'Rangam Career Site',5
                union select 15,'TSC Candidate',6
                union select 16,'SourceVets (ViaQuest)',7
                union select 17,'RCI Veteran',8
                union select 18,'Pipeline',9
			 union select 19,'Veteran/Millatry',12
			 union select 21,'Student',21
			order by id asc
			END

	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

