create procedure [app].[StackPeekInt]
(
	@Value int output
	,@IntBuffer varbinary(max)
)
as
set @Value= cast(@IntBuffer as int)
